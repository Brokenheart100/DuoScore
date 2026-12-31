import 'dart:ui' as ui;

import '../../../data/services/pdf_service.dart';
import '../../../data/services/layout_service.dart';
import '../../../data/database/music_store.dart';
import '../../../data/database/workspace_database.dart';
import '../../../domain/library_repository.dart';

Future<PageMask> renderMask(
  PageKey key,
  Score score,
  RasterSource raster,
) async {
  final g = score.pages[key.page - 1];
  final image = await raster.render(key.page - 1, (g.width * 4).ceil());
  if (image == null) throw StateError('无法渲染第 ${key.page} 页');
  try {
    final rgba = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (rgba == null) throw StateError('无法获取页面像素');
    final data = await packRgba(rgba.buffer.asUint8List());
    return PageMask(
      workspaceId: key.workspace,
      job: key.job,
      number: key.page,
      pixelsWide: image.width,
      pixelsHigh: image.height,
      sx: image.width / g.width,
      sy: image.height / g.height,
      compressed: data,
    );
  } finally {
    image.dispose();
  }
}
