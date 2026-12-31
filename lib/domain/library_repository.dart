import 'page_geometry.dart';

typedef Recent = ({String id, String name, int opened});

class Score {
  const Score(this.id, this.name, this.source, this.digest, this.pages);
  final String id, name, source, digest;
  final List<PageGeometry> pages;
}

class LibraryError implements Exception {
  const LibraryError(this.message);
  final String message;
  @override
  String toString() => message;
}

abstract interface class LibraryRepository {
  Future<Score> importPdf(String path);
  Future<Score> reopen(String id);
  Stream<List<Recent>> recent();
  Stream<int> watchRevision(String id);
}
