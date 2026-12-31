import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../data/repositories/project_archive.dart';
import '../../../domain/library_repository.dart';
import '../../../i18n/translations.g.dart';

class ReaderState {
  const ReaderState({this.score, this.busy = false, this.error});
  final Score? score;
  final bool busy;
  final String? error;
}

final readerProvider = NotifierProvider<ReaderModel, ReaderState>(
  ReaderModel.new,
);

class ReaderModel extends Notifier<ReaderState> {
  int _request = 0;
  @override
  ReaderState build() => const ReaderState();

  Future<void> open(
    String path, {
    ConflictChoice? choose,
    String entry = 'picker',
  }) {
    final project = RegExp(
      r'\.(duoscore|bak)$',
      caseSensitive: false,
    ).hasMatch(path);
    return _load(
      (repo) async {
        if (!project) return repo.importPdf(path);
        final id = await ref.read(archiveProvider)!.open(path, choose: choose);
        return id == null ? null : await repo.reopen(id);
      },
      entry: entry,
      target: path,
      kind: project ? 'project' : 'pdf',
    );
  }

  Future<void> reopen(String id) => _load(
    (repo) => repo.reopen(id),
    entry: 'recent',
    target: id,
    kind: 'workspace',
  );

  void home() {
    _request++;
    state = const ReaderState();
  }

  void clearError() =>
      state = ReaderState(score: state.score, busy: state.busy);
  void report(String message) =>
      state = ReaderState(score: state.score, error: message);

  Future<void> _load(
    Future<Score?> Function(LibraryRepository) read, {
    required String entry,
    required String target,
    required String kind,
  }) async {
    final log = ref.read(logProvider);
    final op = log.nextId('open');
    final watch = Stopwatch()..start();
    final ticket = ++_request;
    final previous = state.score;
    final started = switch (kind) {
      'workspace' => '开始恢复工作区',
      'project' => '开始打开工程',
      _ => '开始打开 PDF',
    };
    final succeeded = switch (kind) {
      'workspace' => '已恢复工作区',
      'project' => '已打开工程',
      _ => '已打开 PDF',
    };
    final failed = switch (kind) {
      'workspace' => '恢复工作区失败',
      'project' => '打开工程失败',
      _ => '打开 PDF 失败',
    };
    state = ReaderState(score: previous, busy: true);
    log.info(
      'library.open_started',
      started,
      data: {
        'op': op,
        'entry': entry,
        'kind': kind,
        if (kind == 'workspace') 'workspace': target else 'path': target,
        if (previous != null) 'from_workspace': previous.id,
      },
    );
    try {
      final result = await read(ref.read(libraryProvider));
      if (!ref.mounted || ticket != _request) {
        log.debug(
          'library.open_discarded',
          '打开结果已过期，已忽略',
          data: {
            'op': op,
            'entry': entry,
            'kind': kind,
            'reason': ref.mounted ? 'superseded' : 'unmounted',
            'duration_ms': watch.elapsedMilliseconds,
          },
        );
        return;
      }
      if (result == null) {
        state = ReaderState(score: previous);
        log.info(
          'library.open_cancelled',
          '已取消打开',
          data: {
            'op': op,
            'entry': entry,
            'kind': kind,
            'duration_ms': watch.elapsedMilliseconds,
          },
        );
        return;
      }
      state = ReaderState(score: result);
      log.info(
        'library.open_succeeded',
        succeeded,
        data: {
          'op': op,
          'entry': entry,
          'kind': kind,
          'workspace': result.id,
          'name': result.name,
          'pages': result.pages.length,
          'duration_ms': watch.elapsedMilliseconds,
        },
      );
    } catch (e, st) {
      final message = switch (e) {
        LibraryError() => e.message,
        FileSystemException() => t.reader.errors.fileRead,
        _ => t.reader.errors.openWorkspace,
      };
      log.error(
        'library.open_failed',
        failed,
        data: {
          'op': op,
          'entry': entry,
          'kind': kind,
          if (kind == 'workspace') 'workspace': target else 'path': target,
          'reason': message,
          'duration_ms': watch.elapsedMilliseconds,
        },
        error: e,
        stackTrace: st,
      );
      if (ref.mounted && ticket == _request) report(message);
    }
  }
}
