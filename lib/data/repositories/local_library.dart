import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import '../../domain/library_repository.dart';
import '../../domain/page_geometry.dart';
import '../database/workspace_database.dart';
import 'project_archive.dart';

class LocalLibrary implements LibraryRepository {
  LocalLibrary(this.db, this.root, this.inspect);
  final WorkspaceDatabase db;
  final Directory root;
  final Future<List<PageGeometry>> Function(String) inspect;

  late final archives = ProjectArchive(db, root, inspect, _id);
  static String _id() {
    final rng = Random.secure();
    return List.generate(
      16,
      (_) => rng.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  Future<String> _digest(File file) async =>
      (await sha256.bind(file.openRead()).first).toString();

  @override
  Future<Score> importPdf(String path) async {
    final input = File(path);
    if (!await input.exists()) throw const LibraryError('找不到 PDF 文件，请检查路径。');
    final id = _id(), name = p.basename(path);
    final folder = Directory(p.join(root.path, 'sources'));
    await folder.create(recursive: true);
    final target = File(p.join(folder.path, '$id.pdf'));
    await target.create(exclusive: true);
    try {
      final digest = await _digest(input);
      await input.copy(target.path);
      if (await _digest(target) != digest) {
        throw const LibraryError('复制时文件发生变化，请重新打开。');
      }
      final pages = await inspect(target.path);
      final project = Project(
        workspaceId: id,
        projectId: _id(),
        name: name,
        digest: digest,
        source: p.relative(target.path, from: root.path),
        opened: DateTime.now().microsecondsSinceEpoch,
        revision: 0,
      );
      await db.transaction(() async {
        await db.insertWorkspace(project, [
          for (final (i, g) in pages.indexed)
            Page(
              workspaceId: id,
              number: i + 1,
              width: g.width,
              height: g.height,
              rotation: g.rotation,
              unit: g.unit,
              mediaBox: _encode(g.media),
              cropBox: _encode(g.crop),
            ),
        ]);
        await db
            .into(db.archiveLinks)
            .insert(
              ArchiveLink(workspaceId: id, original: input.absolute.path),
            );
      });
      return Score(id, name, target.path, digest, List.unmodifiable(pages));
    } catch (_) {
      if (await target.exists()) await target.delete();
      rethrow;
    }
  }

  @override
  Future<Score> reopen(String id) async {
    await archives.recover(id);
    final project = await db.byId(id).getSingle();
    final source = File(p.join(root.path, project.source));
    if (!await source.exists() || await _digest(source) != project.digest) {
      throw const LibraryError('本机副本已丢失或被修改，请重新导入原始 PDF。');
    }
    final pages = await db.orderedPages(id);
    if (pages.isEmpty) throw const LibraryError('本机工作区缺少页面。');
    await db.touch(id);
    return Score(
      id,
      project.name,
      source.path,
      project.digest,
      List.unmodifiable(
        pages.map(
          (r) => PageGeometry(
            _decode(r.mediaBox),
            _decode(r.cropBox),
            r.rotation,
            unit: r.unit,
          ),
        ),
      ),
    );
  }

  @override
  Stream<List<Recent>> recent() => db.recent().map(
    (rows) => List.unmodifiable(
      rows.map((r) => (id: r.workspaceId, name: r.name, opened: r.opened)),
    ),
  );
  @override
  Stream<int> watchRevision(String id) =>
      db.byId(id).watchSingle().map((p) => p.revision).distinct();

  String _encode(Box b) => jsonEncode([b.left, b.bottom, b.right, b.top]);
  Box _decode(String s) {
    final v = (jsonDecode(s) as List).cast<num>();
    return (
      left: v[0].toDouble(),
      bottom: v[1].toDouble(),
      right: v[2].toDouble(),
      top: v[3].toDouble(),
    );
  }
}
