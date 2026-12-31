import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import '../../domain/library_repository.dart';
import '../../domain/recognition.dart';

typedef Records = Map<String, List<Json>>;

const sections = {
  'recognition/score.json': [
    'pages',
    'recognition_jobs',
    'recognition_pages',
    'page_publications',
    'recognition_font_trials',
    'systems',
    'staves',
    'measures',
    'chords',
    'notes',
    'context_events',
    'review_issues',
  ],
  'corrections/edits.json': ['corrections', 'pending_edits'],
  'styles/styles.json': ['styles'],
  'settings/project.json': ['recognition_settings', 'project_settings'],
};
const perPage = ['annotation_groups', 'annotations', 'edit_layers'];
final portableTables = [...sections.values.expand((v) => v), ...perPage];

const _pdf = 'source/original.pdf';
const _manifest = 'manifest.json';
const _limit = 256 * 1024 * 1024;

void requirePackage(bool valid) {
  if (!valid) throw const LibraryError('工程内容损坏或不完整，请打开 .bak 备份或从最近工程恢复。');
}

String checksum(List<int> data) => sha256.convert(data).toString();

class ProjectPackage {
  ProjectPackage(this.header, this.tables);
  final Json header;
  final Records tables;
  int get revision => header['revision'];
  int get count => header['pages'].length;
  String get project => header['project'];
  String get digest => header['sha256'];

  Future<String> pack(String source, String output) => Isolate.run(() {
    final input = File(source);
    if (input.lengthSync() > _limit) {
      throw const LibraryError('原稿超过工程包 256 MiB 上限。');
    }
    final pdf = input.readAsBytesSync();
    if (checksum(pdf) != digest) throw const LibraryError('原稿摘要变化，请重新导入。');
    final parts = <String, List<int>>{_pdf: pdf};
    for (final e in sections.entries) {
      parts[e.key] = utf8.encode(
        jsonEncode({for (final t in e.value) t: tables[t]}),
      );
    }
    final groups = <int, Json>{
      for (var n = 1; n <= count; n++)
        n: {for (final t in perPage) t: <Json>[]},
    };
    for (final t in perPage) {
      for (final r in tables[t]!) {
        final n = r['number'] as int;
        groups[n == 0 ? 1 : n]![t].add(r);
      }
    }
    for (final e in groups.entries) {
      parts['annotations/page-${e.key}.json'] = utf8.encode(
        jsonEncode(e.value),
      );
    }
    parts[_manifest] = utf8.encode(
      jsonEncode({
        ...header,
        'files': {for (final e in parts.entries) e.key: checksum(e.value)},
      }),
    );
    final zip = Archive();
    for (final e in parts.entries) {
      zip.addFile(
        ArchiveFile.bytes(e.key, e.value)..compression = CompressionType.none,
      );
    }
    final bytes = ZipEncoder().encodeBytes(zip);
    if (bytes.length > _limit) {
      throw const LibraryError('工程超过 256 MiB 上限，请拆分原稿。');
    }
    File(output).writeAsBytesSync(bytes, flush: true);
    return checksum(bytes);
  });

  static Future<({ProjectPackage package, String hash})> read(
    String path, {
    String? extract,
  }) => Isolate.run(() {
    try {
      final file = File(path);
      if (file.lengthSync() > _limit) {
        throw const LibraryError('工程超过 256 MiB 读取上限。');
      }
      final bytes = file.readAsBytesSync();
      final decoder = ZipDecoder();
      final zip = decoder.decodeBytes(bytes, throwOnError: true);
      requirePackage(
        zip.length <= 5006 &&
            decoder.directory.fileHeaders.length == zip.length,
      );
      var total = 0;
      final parts = <String, Uint8List>{};
      for (final entry in zip) {
        final name = entry.name;
        if (!entry.isFile ||
            entry.isSymbolicLink ||
            !(name == _pdf ||
                name == _manifest ||
                sections.containsKey(name) ||
                RegExp(r'^annotations/page-[1-9][0-9]*\.json$')
                    .hasMatch(name))) {
          throw const LibraryError('工程含非法路径或未知文件，请检查来源。');
        }
        total += entry.size;
        requirePackage(
          entry.compression == CompressionType.none &&
              entry.size >= 0 &&
              total <= _limit,
        );
        final data = entry.content;
        requirePackage(
          data.length == entry.size && getCrc32(data) == entry.crc32,
        );
        parts[name] = data;
      }
      Json parse(String key) =>
          jsonDecode(utf8.decode(parts.remove(key)!)) as Json;
      final h = parse(_manifest);
      final version = h['version'] as int;
      if (version > 1) {
        throw const LibraryError('工程由新版 DuoScore 创建，请升级后再打开，或另存为其他文件。');
      }
      requirePackage(
        h['format'] == 'DuoScore' &&
            version >= 0 &&
            h['revision'] is int &&
            h['revision'] >= 0 &&
            h['project'] is String &&
            h['name'] is String &&
            p.basename(h['name']) == h['name'],
      );
      // The pilot format stored only the page count. Upgrade in memory.
      if (version == 0) {
        final count = h.remove('pageCount') as int;
        requirePackage(count > 0 && count <= 5000);
        h['pages'] = List.generate(count, (i) => i + 1);
        h['version'] = 1;
      }
      final order = h['pages'] as List;
      requirePackage(
        order.isNotEmpty &&
            order.length <= 5000 &&
            order.indexed.every((e) => e.$1 + 1 == e.$2),
      );
      final files = h.remove('files') as Json;
      requirePackage(
        parts.length == files.length &&
            parts.entries.every((e) => checksum(e.value) == files[e.key]) &&
            files[_pdf] == h['sha256'],
      );
      final pdf = parts.remove(_pdf)!;
      final rows = <String, List<Json>>{for (final t in portableTables) t: []};
      void section(String key, List<String> names, [int? page]) {
        final values = parse(key);
        requirePackage(values.length == names.length);
        for (final t in names) {
          for (final r in (values[t] as List).cast<Json>()) {
            final n = r['number'];
            if (n != null) {
              requirePackage(
                n is int &&
                    n <= (order.length) &&
                    n >= (t == 'edit_layers' ? 0 : 1) &&
                    (page == null || page == (n == 0 ? 1 : n)),
              );
            }
            rows[t]!.add(r);
          }
        }
      }

      for (final e in sections.entries) {
        section(e.key, e.value);
      }
      for (final n in order) {
        section('annotations/page-$n.json', perPage, n);
      }
      requirePackage(parts.isEmpty && rows['pages']!.length == order.length);
      // Each annotation must occur once in its group's ordered member list.
      final membership = {
        for (final m in rows['annotations']!)
          (m['job'], m['number'], m['element']): m['group_id'],
      };
      for (final group in rows['annotation_groups']!) {
        for (final id in jsonDecode(group['payload']) as List) {
          requirePackage(
            membership.remove((group['job'], group['number'], id)) ==
                group['element'],
          );
        }
      }
      requirePackage(membership.isEmpty);
      if (extract != null) File(extract).writeAsBytesSync(pdf, flush: true);
      return (package: ProjectPackage(h, rows), hash: checksum(bytes));
    } on LibraryError {
      rethrow;
    } on FileSystemException {
      rethrow;
    } catch (_) {
      throw const LibraryError('无法解析工程，请打开有效的 .duoscore 文件或 .bak 备份。');
    }
  });
}

Future<String> fileHash(File file) async =>
    (await sha256.bind(file.openRead()).first).toString();

Future<void> guardDestination(
  String path,
  String extension,
  List<String?> protected,
  String digest,
) async {
  final target = File(path);
  if (p.extension(path).toLowerCase() != extension) {
    throw LibraryError('请使用 $extension 扩展名。');
  }
  for (final item in protected.whereType<String>()) {
    if (p.equals(item, path) ||
        await target.exists() &&
            await File(item).exists() &&
            await FileSystemEntity.identical(path, item)) {
      throw const LibraryError('不能覆盖原稿或工作区文件，请另选文件名。');
    }
  }
  if (await target.exists() && await fileHash(target) == digest) {
    throw const LibraryError('目标与原稿相同，请另选文件名。');
  }
}
