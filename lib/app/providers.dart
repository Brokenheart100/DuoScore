import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:path/path.dart' as p;

import '../data/repositories/local_library.dart';
import '../data/services/pdf_service.dart';
import '../domain/library_repository.dart';

final pickerProvider = Provider<Future<String?> Function()>(
  (ref) => () async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'PDF 乐谱与 DuoScore 工程',
          extensions: ['pdf', 'duoscore', 'bak'],
        ),
        XTypeGroup(label: 'DuoScore 工程', extensions: ['duoscore', 'bak']),
      ],
    );
    return file?.path;
  },
);

final libraryProvider = Provider<LibraryRepository>(
  (ref) => throw StateError('缺少工作区配置'),
);
final recentProvider = StreamProvider.autoDispose(
  (ref) => ref.watch(libraryProvider).recent(),
);
final revisionProvider = StreamProvider.autoDispose.family<int, String>(
  (ref, id) => ref.watch(libraryProvider).watchRevision(id),
);
final rasterProvider = Provider.autoDispose.family<RasterSource, String>((
  ref,
  path,
) {
  final cache = PdfRasterCache(path);
  ref.onDispose(cache.close);
  return cache;
});

final archiveProvider = Provider((ref) {
  final lib = ref.watch(libraryProvider);
  return lib is LocalLibrary ? lib.archives : null;
});
final archiveStateProvider = StreamProvider.autoDispose.family<bool, String>(
  (ref, id) =>
      ref
          .watch(archiveProvider)
          ?.db
          .byId(id)
          .watchSingle()
          .map((r) => r.revision == r.archivedRevision)
          .distinct() ??
      Stream.value(false),
);
final destinationProvider = Provider<Future<String?> Function(String, String)>(
  (_) => (name, ext) async {
    final location = await getSaveLocation(
      suggestedName: '$name.$ext',
      acceptedTypeGroups: [
        XTypeGroup(
          label: ext == 'pdf' ? 'PDF 文档' : 'DuoScore 工程',
          extensions: [ext],
        ),
      ],
    );
    if (location == null) return null;
    if (p.extension(location.path).isNotEmpty) return location.path;
    final path = '${location.path}.$ext';
    if (await File(path).exists()) {
      throw LibraryError('同名文件已存在，请指定带 .$ext 扩展名的文件名。');
    }
    return path;
  },
);
