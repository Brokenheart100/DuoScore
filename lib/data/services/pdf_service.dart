import 'dart:ffi';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:ffi/ffi.dart';
import 'package:pdfium_dart/pdfium_dart.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../domain/library_repository.dart';
import '../../domain/page_geometry.dart';

Future<PdfDocument> _open(String path) async {
  try {
    final doc = await PdfDocument.openFile(path, useProgressiveLoading: false);
    if (doc.isEncrypted || doc.pages.isEmpty) {
      final encrypted = doc.isEncrypted;
      await doc.dispose();
      throw LibraryError(encrypted ? 'PDF 受密码保护，请先解密。' : 'PDF 中没有页面。');
    }
    return doc;
  } on PdfPasswordException {
    throw const LibraryError('PDF 受密码保护，请先解密。');
  } on PdfException {
    throw const LibraryError('PDF 已损坏或格式不受支持。');
  }
}

Future<List<PageGeometry>> inspectPdf(String path) async {
  final doc = await _open(path);
  try {
    // Access the same PDFium module under pdfrx's worker lock. No handle escapes.
    return await doc.useNativeDocumentHandle((address) {
      final api = getPdfium(), handle = FPDF_DOCUMENT.fromAddress(address);
      final coords = calloc<Float>(4);
      try {
        return List.generate(doc.pages.length, (i) {
          final page = api.FPDF_LoadPage(handle, i);
          if (page == nullptr) throw LibraryError('无法读取第 ${i + 1} 页。');
          try {
            Box? box(bool media) {
              final read = media
                  ? api.FPDFPage_GetMediaBox
                  : api.FPDFPage_GetCropBox;
              if (read(page, coords, coords + 1, coords + 2, coords + 3) == 0) {
                return null;
              }
              return (
                left: coords[0],
                bottom: coords[1],
                right: coords[2],
                top: coords[3],
              );
            }

            final media = box(true);
            if (media == null) throw const LibraryError('缺少 PDF 页面边界。');
            final geometry = PageGeometry(
              media,
              box(false) ?? media,
              doc.pages[i].rotation.index * 90,
            );
            if (!(geometry.width > 0 && geometry.height > 0) ||
                (geometry.width - doc.pages[i].width).abs() > .1 ||
                (geometry.height - doc.pages[i].height).abs() > .1) {
              throw LibraryError('第 ${i + 1} 页裁剪或单位异常。');
            }
            return geometry;
          } finally {
            api.FPDF_ClosePage(page);
          }
        }, growable: false);
      } finally {
        calloc.free(coords);
      }
    });
  } finally {
    await doc.dispose();
  }
}

abstract interface class RasterSource {
  Future<ui.Image?> render(int index, int width);
  Future<void> close();
}

/// Entries belong to a single document. Consumers own cloned image handles.
class PdfRasterCache implements RasterSource {
  PdfRasterCache(String path) : _document = _open(path);
  final Future<PdfDocument> _document;
  final _cache = <(int, int), ui.Image>{};
  static const budget = 96 * 1024 * 1024;
  int _bytes = 0;
  bool _closed = false;
  static int bytes(ui.Image image) => image.width * image.height * 4;

  @override
  Future<ui.Image?> render(int index, int width) async {
    final document = await _document;
    if (_closed) return null;
    final page = document.pages[index], ratio = page.height / page.width;
    final w = max(1, min(width, min(4096, sqrt(12000000 / ratio).floor())));
    final h = max(1, (w * ratio).round());
    final key = (index, w);
    var image = _cache.remove(key);
    if (image == null) {
      final bitmap = await page.render(
        width: w,
        height: h,
        fullWidth: w.toDouble(),
        fullHeight: h.toDouble(),
        backgroundColor: 0xffffffff,
      );
      if (bitmap == null) return null;
      try {
        if (_closed) return null;
        image = await bitmap.createImage();
      } finally {
        bitmap.dispose();
      }
      if (_closed) {
        image.dispose();
        return null;
      }
      _bytes += bytes(image);
      final old = _cache.remove(key);
      if (old != null) {
        _bytes -= bytes(old);
        old.dispose();
      }
    }
    _cache[key] = image;
    final result = image.clone();
    while (_bytes > budget || _cache.length > 64) {
      final removed = _cache.remove(_cache.keys.first)!;
      _bytes -= bytes(removed);
      removed.dispose();
    }
    return result;
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    for (final image in _cache.values) {
      image.dispose();
    }
    _cache.clear();
    await (await _document).dispose();
  }
}
