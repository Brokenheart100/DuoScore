import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../data/repositories/project_archive.dart';
import '../../../domain/library_repository.dart';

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

  Future<void> open(String path, {ConflictChoice? choose}) => _load((
    repo,
  ) async {
    if (!RegExp(r'\.(duoscore|bak)$', caseSensitive: false).hasMatch(path)) {
      return repo.importPdf(path);
    }
    final id = await ref.read(archiveProvider)!.open(path, choose: choose);
    return id == null ? state.score : await repo.reopen(id);
  });
  Future<void> reopen(String id) => _load((repo) => repo.reopen(id));
  void home() {
    _request++;
    state = const ReaderState();
  }

  void clearError() =>
      state = ReaderState(score: state.score, busy: state.busy);
  void report(String message) =>
      state = ReaderState(score: state.score, error: message);

  Future<void> _load(Future<Score?> Function(LibraryRepository) read) async {
    final ticket = ++_request;
    state = ReaderState(score: state.score, busy: true);
    try {
      final result = await read(ref.read(libraryProvider));
      if (ref.mounted && ticket == _request) state = ReaderState(score: result);
    } catch (e) {
      if (ref.mounted && ticket == _request) {
        report(switch (e) {
          LibraryError() => e.message,
          FileSystemException() => '无法读写文件，请检查权限和磁盘空间。',
          _ => '无法打开工作区，请检查文件格式、存储空间或应用版本。',
        });
      }
    }
  }
}
