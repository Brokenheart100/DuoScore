import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:path/path.dart' as p;

import '../data/repositories/local_library.dart';
import '../data/services/app_log.dart';
import '../data/services/pdf_service.dart';
import '../domain/library_repository.dart';
import '../i18n/translations.g.dart';

final pickerProvider = Provider<Future<String?> Function()>(
  (ref) => () async {
    final file = await openFile(
      acceptedTypeGroups: [
        XTypeGroup(
          label: t.app.filePicker.pdfOrProject,
          extensions: ['pdf', 'duoscore', 'bak'],
        ),
        XTypeGroup(
          label: t.app.filePicker.project,
          extensions: ['duoscore', 'bak'],
        ),
      ],
    );
    return file?.path;
  },
);

final libraryProvider = Provider<LibraryRepository>(
  (ref) => throw StateError(t.app.errors.missingWorkspace),
);

/// The composition root overrides this with the process-wide logger created in
/// `main`. Tests can override it with an in-memory logger to inspect events.
final logProvider = Provider<AppLog>((ref) => AppLog.inMemory());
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
          label: ext == 'pdf'
              ? t.app.filePicker.pdfDocument
              : t.app.filePicker.project,
          extensions: [ext],
        ),
      ],
    );
    if (location == null) return null;
    if (p.extension(location.path).isNotEmpty) return location.path;
    final path = '${location.path}.$ext';
    if (await File(path).exists()) {
      throw LibraryError(t.app.errors.duplicateFile(ext: ext));
    }
    return path;
  },
);
