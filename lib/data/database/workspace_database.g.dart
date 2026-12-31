// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workspace_database.dart';

// ignore_for_file: type=lint
class $ProjectsTable extends Projects with TableInfo<$ProjectsTable, Project> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _digestMeta = const VerificationMeta('digest');
  @override
  late final GeneratedColumn<String> digest = GeneratedColumn<String>(
    'digest',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openedMeta = const VerificationMeta('opened');
  @override
  late final GeneratedColumn<int> opened = GeneratedColumn<int>(
    'opened',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _archivedRevisionMeta = const VerificationMeta(
    'archivedRevision',
  );
  @override
  late final GeneratedColumn<int> archivedRevision = GeneratedColumn<int>(
    'archived_revision',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    workspaceId,
    projectId,
    name,
    digest,
    source,
    opened,
    revision,
    archivedRevision,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'projects';
  @override
  VerificationContext validateIntegrity(
    Insertable<Project> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('digest')) {
      context.handle(
        _digestMeta,
        digest.isAcceptableOrUnknown(data['digest']!, _digestMeta),
      );
    } else if (isInserting) {
      context.missing(_digestMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('opened')) {
      context.handle(
        _openedMeta,
        opened.isAcceptableOrUnknown(data['opened']!, _openedMeta),
      );
    } else if (isInserting) {
      context.missing(_openedMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('archived_revision')) {
      context.handle(
        _archivedRevisionMeta,
        archivedRevision.isAcceptableOrUnknown(
          data['archived_revision']!,
          _archivedRevisionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId};
  @override
  Project map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Project(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      digest: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}digest'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      opened: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opened'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      archivedRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archived_revision'],
      ),
    );
  }

  @override
  $ProjectsTable createAlias(String alias) {
    return $ProjectsTable(attachedDatabase, alias);
  }
}

class Project extends DataClass implements Insertable<Project> {
  final String workspaceId;
  final String projectId;
  final String name;
  final String digest;
  final String source;
  final int opened;
  final int revision;
  final int? archivedRevision;
  const Project({
    required this.workspaceId,
    required this.projectId,
    required this.name,
    required this.digest,
    required this.source,
    required this.opened,
    required this.revision,
    this.archivedRevision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    map['project_id'] = Variable<String>(projectId);
    map['name'] = Variable<String>(name);
    map['digest'] = Variable<String>(digest);
    map['source'] = Variable<String>(source);
    map['opened'] = Variable<int>(opened);
    map['revision'] = Variable<int>(revision);
    if (!nullToAbsent || archivedRevision != null) {
      map['archived_revision'] = Variable<int>(archivedRevision);
    }
    return map;
  }

  ProjectsCompanion toCompanion(bool nullToAbsent) {
    return ProjectsCompanion(
      workspaceId: Value(workspaceId),
      projectId: Value(projectId),
      name: Value(name),
      digest: Value(digest),
      source: Value(source),
      opened: Value(opened),
      revision: Value(revision),
      archivedRevision: archivedRevision == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedRevision),
    );
  }

  factory Project.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Project(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      projectId: serializer.fromJson<String>(json['projectId']),
      name: serializer.fromJson<String>(json['name']),
      digest: serializer.fromJson<String>(json['digest']),
      source: serializer.fromJson<String>(json['source']),
      opened: serializer.fromJson<int>(json['opened']),
      revision: serializer.fromJson<int>(json['revision']),
      archivedRevision: serializer.fromJson<int?>(json['archivedRevision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'projectId': serializer.toJson<String>(projectId),
      'name': serializer.toJson<String>(name),
      'digest': serializer.toJson<String>(digest),
      'source': serializer.toJson<String>(source),
      'opened': serializer.toJson<int>(opened),
      'revision': serializer.toJson<int>(revision),
      'archivedRevision': serializer.toJson<int?>(archivedRevision),
    };
  }

  Project copyWith({
    String? workspaceId,
    String? projectId,
    String? name,
    String? digest,
    String? source,
    int? opened,
    int? revision,
    Value<int?> archivedRevision = const Value.absent(),
  }) => Project(
    workspaceId: workspaceId ?? this.workspaceId,
    projectId: projectId ?? this.projectId,
    name: name ?? this.name,
    digest: digest ?? this.digest,
    source: source ?? this.source,
    opened: opened ?? this.opened,
    revision: revision ?? this.revision,
    archivedRevision: archivedRevision.present
        ? archivedRevision.value
        : this.archivedRevision,
  );
  Project copyWithCompanion(ProjectsCompanion data) {
    return Project(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      name: data.name.present ? data.name.value : this.name,
      digest: data.digest.present ? data.digest.value : this.digest,
      source: data.source.present ? data.source.value : this.source,
      opened: data.opened.present ? data.opened.value : this.opened,
      revision: data.revision.present ? data.revision.value : this.revision,
      archivedRevision: data.archivedRevision.present
          ? data.archivedRevision.value
          : this.archivedRevision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Project(')
          ..write('workspaceId: $workspaceId, ')
          ..write('projectId: $projectId, ')
          ..write('name: $name, ')
          ..write('digest: $digest, ')
          ..write('source: $source, ')
          ..write('opened: $opened, ')
          ..write('revision: $revision, ')
          ..write('archivedRevision: $archivedRevision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    workspaceId,
    projectId,
    name,
    digest,
    source,
    opened,
    revision,
    archivedRevision,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Project &&
          other.workspaceId == this.workspaceId &&
          other.projectId == this.projectId &&
          other.name == this.name &&
          other.digest == this.digest &&
          other.source == this.source &&
          other.opened == this.opened &&
          other.revision == this.revision &&
          other.archivedRevision == this.archivedRevision);
}

class ProjectsCompanion extends UpdateCompanion<Project> {
  final Value<String> workspaceId;
  final Value<String> projectId;
  final Value<String> name;
  final Value<String> digest;
  final Value<String> source;
  final Value<int> opened;
  final Value<int> revision;
  final Value<int?> archivedRevision;
  final Value<int> rowid;
  const ProjectsCompanion({
    this.workspaceId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.name = const Value.absent(),
    this.digest = const Value.absent(),
    this.source = const Value.absent(),
    this.opened = const Value.absent(),
    this.revision = const Value.absent(),
    this.archivedRevision = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProjectsCompanion.insert({
    required String workspaceId,
    required String projectId,
    required String name,
    required String digest,
    required String source,
    required int opened,
    this.revision = const Value.absent(),
    this.archivedRevision = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       projectId = Value(projectId),
       name = Value(name),
       digest = Value(digest),
       source = Value(source),
       opened = Value(opened);
  static Insertable<Project> custom({
    Expression<String>? workspaceId,
    Expression<String>? projectId,
    Expression<String>? name,
    Expression<String>? digest,
    Expression<String>? source,
    Expression<int>? opened,
    Expression<int>? revision,
    Expression<int>? archivedRevision,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (projectId != null) 'project_id': projectId,
      if (name != null) 'name': name,
      if (digest != null) 'digest': digest,
      if (source != null) 'source': source,
      if (opened != null) 'opened': opened,
      if (revision != null) 'revision': revision,
      if (archivedRevision != null) 'archived_revision': archivedRevision,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProjectsCompanion copyWith({
    Value<String>? workspaceId,
    Value<String>? projectId,
    Value<String>? name,
    Value<String>? digest,
    Value<String>? source,
    Value<int>? opened,
    Value<int>? revision,
    Value<int?>? archivedRevision,
    Value<int>? rowid,
  }) {
    return ProjectsCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      projectId: projectId ?? this.projectId,
      name: name ?? this.name,
      digest: digest ?? this.digest,
      source: source ?? this.source,
      opened: opened ?? this.opened,
      revision: revision ?? this.revision,
      archivedRevision: archivedRevision ?? this.archivedRevision,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (digest.present) {
      map['digest'] = Variable<String>(digest.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (opened.present) {
      map['opened'] = Variable<int>(opened.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (archivedRevision.present) {
      map['archived_revision'] = Variable<int>(archivedRevision.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectsCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('projectId: $projectId, ')
          ..write('name: $name, ')
          ..write('digest: $digest, ')
          ..write('source: $source, ')
          ..write('opened: $opened, ')
          ..write('revision: $revision, ')
          ..write('archivedRevision: $archivedRevision, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PagesTable extends Pages with TableInfo<$PagesTable, Page> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<double> width = GeneratedColumn<double>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<double> height = GeneratedColumn<double>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rotationMeta = const VerificationMeta(
    'rotation',
  );
  @override
  late final GeneratedColumn<int> rotation = GeneratedColumn<int>(
    'rotation',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<double> unit = GeneratedColumn<double>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaBoxMeta = const VerificationMeta(
    'mediaBox',
  );
  @override
  late final GeneratedColumn<String> mediaBox = GeneratedColumn<String>(
    'media_box',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cropBoxMeta = const VerificationMeta(
    'cropBox',
  );
  @override
  late final GeneratedColumn<String> cropBox = GeneratedColumn<String>(
    'crop_box',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    workspaceId,
    number,
    width,
    height,
    rotation,
    unit,
    mediaBox,
    cropBox,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pages';
  @override
  VerificationContext validateIntegrity(
    Insertable<Page> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    if (data.containsKey('rotation')) {
      context.handle(
        _rotationMeta,
        rotation.isAcceptableOrUnknown(data['rotation']!, _rotationMeta),
      );
    } else if (isInserting) {
      context.missing(_rotationMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('media_box')) {
      context.handle(
        _mediaBoxMeta,
        mediaBox.isAcceptableOrUnknown(data['media_box']!, _mediaBoxMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaBoxMeta);
    }
    if (data.containsKey('crop_box')) {
      context.handle(
        _cropBoxMeta,
        cropBox.isAcceptableOrUnknown(data['crop_box']!, _cropBoxMeta),
      );
    } else if (isInserting) {
      context.missing(_cropBoxMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, number};
  @override
  Page map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Page(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}height'],
      )!,
      rotation: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rotation'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}unit'],
      )!,
      mediaBox: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_box'],
      )!,
      cropBox: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}crop_box'],
      )!,
    );
  }

  @override
  $PagesTable createAlias(String alias) {
    return $PagesTable(attachedDatabase, alias);
  }
}

class Page extends DataClass implements Insertable<Page> {
  final String workspaceId;
  final int number;
  final double width;
  final double height;
  final int rotation;
  final double unit;
  final String mediaBox;
  final String cropBox;
  const Page({
    required this.workspaceId,
    required this.number,
    required this.width,
    required this.height,
    required this.rotation,
    required this.unit,
    required this.mediaBox,
    required this.cropBox,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    map['number'] = Variable<int>(number);
    map['width'] = Variable<double>(width);
    map['height'] = Variable<double>(height);
    map['rotation'] = Variable<int>(rotation);
    map['unit'] = Variable<double>(unit);
    map['media_box'] = Variable<String>(mediaBox);
    map['crop_box'] = Variable<String>(cropBox);
    return map;
  }

  PagesCompanion toCompanion(bool nullToAbsent) {
    return PagesCompanion(
      workspaceId: Value(workspaceId),
      number: Value(number),
      width: Value(width),
      height: Value(height),
      rotation: Value(rotation),
      unit: Value(unit),
      mediaBox: Value(mediaBox),
      cropBox: Value(cropBox),
    );
  }

  factory Page.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Page(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      number: serializer.fromJson<int>(json['number']),
      width: serializer.fromJson<double>(json['width']),
      height: serializer.fromJson<double>(json['height']),
      rotation: serializer.fromJson<int>(json['rotation']),
      unit: serializer.fromJson<double>(json['unit']),
      mediaBox: serializer.fromJson<String>(json['mediaBox']),
      cropBox: serializer.fromJson<String>(json['cropBox']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'number': serializer.toJson<int>(number),
      'width': serializer.toJson<double>(width),
      'height': serializer.toJson<double>(height),
      'rotation': serializer.toJson<int>(rotation),
      'unit': serializer.toJson<double>(unit),
      'mediaBox': serializer.toJson<String>(mediaBox),
      'cropBox': serializer.toJson<String>(cropBox),
    };
  }

  Page copyWith({
    String? workspaceId,
    int? number,
    double? width,
    double? height,
    int? rotation,
    double? unit,
    String? mediaBox,
    String? cropBox,
  }) => Page(
    workspaceId: workspaceId ?? this.workspaceId,
    number: number ?? this.number,
    width: width ?? this.width,
    height: height ?? this.height,
    rotation: rotation ?? this.rotation,
    unit: unit ?? this.unit,
    mediaBox: mediaBox ?? this.mediaBox,
    cropBox: cropBox ?? this.cropBox,
  );
  Page copyWithCompanion(PagesCompanion data) {
    return Page(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      number: data.number.present ? data.number.value : this.number,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      rotation: data.rotation.present ? data.rotation.value : this.rotation,
      unit: data.unit.present ? data.unit.value : this.unit,
      mediaBox: data.mediaBox.present ? data.mediaBox.value : this.mediaBox,
      cropBox: data.cropBox.present ? data.cropBox.value : this.cropBox,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Page(')
          ..write('workspaceId: $workspaceId, ')
          ..write('number: $number, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('rotation: $rotation, ')
          ..write('unit: $unit, ')
          ..write('mediaBox: $mediaBox, ')
          ..write('cropBox: $cropBox')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    workspaceId,
    number,
    width,
    height,
    rotation,
    unit,
    mediaBox,
    cropBox,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Page &&
          other.workspaceId == this.workspaceId &&
          other.number == this.number &&
          other.width == this.width &&
          other.height == this.height &&
          other.rotation == this.rotation &&
          other.unit == this.unit &&
          other.mediaBox == this.mediaBox &&
          other.cropBox == this.cropBox);
}

class PagesCompanion extends UpdateCompanion<Page> {
  final Value<String> workspaceId;
  final Value<int> number;
  final Value<double> width;
  final Value<double> height;
  final Value<int> rotation;
  final Value<double> unit;
  final Value<String> mediaBox;
  final Value<String> cropBox;
  final Value<int> rowid;
  const PagesCompanion({
    this.workspaceId = const Value.absent(),
    this.number = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.rotation = const Value.absent(),
    this.unit = const Value.absent(),
    this.mediaBox = const Value.absent(),
    this.cropBox = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PagesCompanion.insert({
    required String workspaceId,
    required int number,
    required double width,
    required double height,
    required int rotation,
    required double unit,
    required String mediaBox,
    required String cropBox,
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       number = Value(number),
       width = Value(width),
       height = Value(height),
       rotation = Value(rotation),
       unit = Value(unit),
       mediaBox = Value(mediaBox),
       cropBox = Value(cropBox);
  static Insertable<Page> custom({
    Expression<String>? workspaceId,
    Expression<int>? number,
    Expression<double>? width,
    Expression<double>? height,
    Expression<int>? rotation,
    Expression<double>? unit,
    Expression<String>? mediaBox,
    Expression<String>? cropBox,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (number != null) 'number': number,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (rotation != null) 'rotation': rotation,
      if (unit != null) 'unit': unit,
      if (mediaBox != null) 'media_box': mediaBox,
      if (cropBox != null) 'crop_box': cropBox,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PagesCompanion copyWith({
    Value<String>? workspaceId,
    Value<int>? number,
    Value<double>? width,
    Value<double>? height,
    Value<int>? rotation,
    Value<double>? unit,
    Value<String>? mediaBox,
    Value<String>? cropBox,
    Value<int>? rowid,
  }) {
    return PagesCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      number: number ?? this.number,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      unit: unit ?? this.unit,
      mediaBox: mediaBox ?? this.mediaBox,
      cropBox: cropBox ?? this.cropBox,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (width.present) {
      map['width'] = Variable<double>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<double>(height.value);
    }
    if (rotation.present) {
      map['rotation'] = Variable<int>(rotation.value);
    }
    if (unit.present) {
      map['unit'] = Variable<double>(unit.value);
    }
    if (mediaBox.present) {
      map['media_box'] = Variable<String>(mediaBox.value);
    }
    if (cropBox.present) {
      map['crop_box'] = Variable<String>(cropBox.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PagesCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('number: $number, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('rotation: $rotation, ')
          ..write('unit: $unit, ')
          ..write('mediaBox: $mediaBox, ')
          ..write('cropBox: $cropBox, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecognitionSettingsTable extends RecognitionSettings
    with TableInfo<$RecognitionSettingsTable, RecognitionSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecognitionSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _settingsMeta = const VerificationMeta(
    'settings',
  );
  @override
  late final GeneratedColumn<String> settings = GeneratedColumn<String>(
    'settings',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [workspaceId, settings];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recognition_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecognitionSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('settings')) {
      context.handle(
        _settingsMeta,
        settings.isAcceptableOrUnknown(data['settings']!, _settingsMeta),
      );
    } else if (isInserting) {
      context.missing(_settingsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId};
  @override
  RecognitionSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecognitionSetting(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      settings: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}settings'],
      )!,
    );
  }

  @override
  $RecognitionSettingsTable createAlias(String alias) {
    return $RecognitionSettingsTable(attachedDatabase, alias);
  }
}

class RecognitionSetting extends DataClass
    implements Insertable<RecognitionSetting> {
  final String workspaceId;
  final String settings;
  const RecognitionSetting({required this.workspaceId, required this.settings});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    map['settings'] = Variable<String>(settings);
    return map;
  }

  RecognitionSettingsCompanion toCompanion(bool nullToAbsent) {
    return RecognitionSettingsCompanion(
      workspaceId: Value(workspaceId),
      settings: Value(settings),
    );
  }

  factory RecognitionSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecognitionSetting(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      settings: serializer.fromJson<String>(json['settings']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'settings': serializer.toJson<String>(settings),
    };
  }

  RecognitionSetting copyWith({String? workspaceId, String? settings}) =>
      RecognitionSetting(
        workspaceId: workspaceId ?? this.workspaceId,
        settings: settings ?? this.settings,
      );
  RecognitionSetting copyWithCompanion(RecognitionSettingsCompanion data) {
    return RecognitionSetting(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      settings: data.settings.present ? data.settings.value : this.settings,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecognitionSetting(')
          ..write('workspaceId: $workspaceId, ')
          ..write('settings: $settings')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(workspaceId, settings);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecognitionSetting &&
          other.workspaceId == this.workspaceId &&
          other.settings == this.settings);
}

class RecognitionSettingsCompanion extends UpdateCompanion<RecognitionSetting> {
  final Value<String> workspaceId;
  final Value<String> settings;
  final Value<int> rowid;
  const RecognitionSettingsCompanion({
    this.workspaceId = const Value.absent(),
    this.settings = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecognitionSettingsCompanion.insert({
    required String workspaceId,
    required String settings,
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       settings = Value(settings);
  static Insertable<RecognitionSetting> custom({
    Expression<String>? workspaceId,
    Expression<String>? settings,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (settings != null) 'settings': settings,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecognitionSettingsCompanion copyWith({
    Value<String>? workspaceId,
    Value<String>? settings,
    Value<int>? rowid,
  }) {
    return RecognitionSettingsCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      settings: settings ?? this.settings,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (settings.present) {
      map['settings'] = Variable<String>(settings.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecognitionSettingsCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('settings: $settings, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecognitionJobsTable extends RecognitionJobs
    with TableInfo<$RecognitionJobsTable, RecognitionJob> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecognitionJobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _jobMeta = const VerificationMeta('job');
  @override
  late final GeneratedColumn<String> job = GeneratedColumn<String>(
    'job',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _digestMeta = const VerificationMeta('digest');
  @override
  late final GeneratedColumn<String> digest = GeneratedColumn<String>(
    'digest',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _settingsMeta = const VerificationMeta(
    'settings',
  );
  @override
  late final GeneratedColumn<String> settings = GeneratedColumn<String>(
    'settings',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _engineMeta = const VerificationMeta('engine');
  @override
  late final GeneratedColumn<String> engine = GeneratedColumn<String>(
    'engine',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdMeta = const VerificationMeta(
    'created',
  );
  @override
  late final GeneratedColumn<int> created = GeneratedColumn<int>(
    'created',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    workspaceId,
    job,
    digest,
    settings,
    engine,
    created,
    revision,
    state,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recognition_jobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecognitionJob> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('job')) {
      context.handle(
        _jobMeta,
        job.isAcceptableOrUnknown(data['job']!, _jobMeta),
      );
    } else if (isInserting) {
      context.missing(_jobMeta);
    }
    if (data.containsKey('digest')) {
      context.handle(
        _digestMeta,
        digest.isAcceptableOrUnknown(data['digest']!, _digestMeta),
      );
    } else if (isInserting) {
      context.missing(_digestMeta);
    }
    if (data.containsKey('settings')) {
      context.handle(
        _settingsMeta,
        settings.isAcceptableOrUnknown(data['settings']!, _settingsMeta),
      );
    } else if (isInserting) {
      context.missing(_settingsMeta);
    }
    if (data.containsKey('engine')) {
      context.handle(
        _engineMeta,
        engine.isAcceptableOrUnknown(data['engine']!, _engineMeta),
      );
    } else if (isInserting) {
      context.missing(_engineMeta);
    }
    if (data.containsKey('created')) {
      context.handle(
        _createdMeta,
        created.isAcceptableOrUnknown(data['created']!, _createdMeta),
      );
    } else if (isInserting) {
      context.missing(_createdMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, job};
  @override
  RecognitionJob map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecognitionJob(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      job: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job'],
      )!,
      digest: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}digest'],
      )!,
      settings: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}settings'],
      )!,
      engine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}engine'],
      )!,
      created: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
    );
  }

  @override
  $RecognitionJobsTable createAlias(String alias) {
    return $RecognitionJobsTable(attachedDatabase, alias);
  }
}

class RecognitionJob extends DataClass implements Insertable<RecognitionJob> {
  final String workspaceId;
  final String job;
  final String digest;
  final String settings;
  final String engine;
  final int created;
  final int revision;
  final String state;
  const RecognitionJob({
    required this.workspaceId,
    required this.job,
    required this.digest,
    required this.settings,
    required this.engine,
    required this.created,
    required this.revision,
    required this.state,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    map['job'] = Variable<String>(job);
    map['digest'] = Variable<String>(digest);
    map['settings'] = Variable<String>(settings);
    map['engine'] = Variable<String>(engine);
    map['created'] = Variable<int>(created);
    map['revision'] = Variable<int>(revision);
    map['state'] = Variable<String>(state);
    return map;
  }

  RecognitionJobsCompanion toCompanion(bool nullToAbsent) {
    return RecognitionJobsCompanion(
      workspaceId: Value(workspaceId),
      job: Value(job),
      digest: Value(digest),
      settings: Value(settings),
      engine: Value(engine),
      created: Value(created),
      revision: Value(revision),
      state: Value(state),
    );
  }

  factory RecognitionJob.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecognitionJob(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      job: serializer.fromJson<String>(json['job']),
      digest: serializer.fromJson<String>(json['digest']),
      settings: serializer.fromJson<String>(json['settings']),
      engine: serializer.fromJson<String>(json['engine']),
      created: serializer.fromJson<int>(json['created']),
      revision: serializer.fromJson<int>(json['revision']),
      state: serializer.fromJson<String>(json['state']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'job': serializer.toJson<String>(job),
      'digest': serializer.toJson<String>(digest),
      'settings': serializer.toJson<String>(settings),
      'engine': serializer.toJson<String>(engine),
      'created': serializer.toJson<int>(created),
      'revision': serializer.toJson<int>(revision),
      'state': serializer.toJson<String>(state),
    };
  }

  RecognitionJob copyWith({
    String? workspaceId,
    String? job,
    String? digest,
    String? settings,
    String? engine,
    int? created,
    int? revision,
    String? state,
  }) => RecognitionJob(
    workspaceId: workspaceId ?? this.workspaceId,
    job: job ?? this.job,
    digest: digest ?? this.digest,
    settings: settings ?? this.settings,
    engine: engine ?? this.engine,
    created: created ?? this.created,
    revision: revision ?? this.revision,
    state: state ?? this.state,
  );
  RecognitionJob copyWithCompanion(RecognitionJobsCompanion data) {
    return RecognitionJob(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      job: data.job.present ? data.job.value : this.job,
      digest: data.digest.present ? data.digest.value : this.digest,
      settings: data.settings.present ? data.settings.value : this.settings,
      engine: data.engine.present ? data.engine.value : this.engine,
      created: data.created.present ? data.created.value : this.created,
      revision: data.revision.present ? data.revision.value : this.revision,
      state: data.state.present ? data.state.value : this.state,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecognitionJob(')
          ..write('workspaceId: $workspaceId, ')
          ..write('job: $job, ')
          ..write('digest: $digest, ')
          ..write('settings: $settings, ')
          ..write('engine: $engine, ')
          ..write('created: $created, ')
          ..write('revision: $revision, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    workspaceId,
    job,
    digest,
    settings,
    engine,
    created,
    revision,
    state,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecognitionJob &&
          other.workspaceId == this.workspaceId &&
          other.job == this.job &&
          other.digest == this.digest &&
          other.settings == this.settings &&
          other.engine == this.engine &&
          other.created == this.created &&
          other.revision == this.revision &&
          other.state == this.state);
}

class RecognitionJobsCompanion extends UpdateCompanion<RecognitionJob> {
  final Value<String> workspaceId;
  final Value<String> job;
  final Value<String> digest;
  final Value<String> settings;
  final Value<String> engine;
  final Value<int> created;
  final Value<int> revision;
  final Value<String> state;
  final Value<int> rowid;
  const RecognitionJobsCompanion({
    this.workspaceId = const Value.absent(),
    this.job = const Value.absent(),
    this.digest = const Value.absent(),
    this.settings = const Value.absent(),
    this.engine = const Value.absent(),
    this.created = const Value.absent(),
    this.revision = const Value.absent(),
    this.state = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecognitionJobsCompanion.insert({
    required String workspaceId,
    required String job,
    required String digest,
    required String settings,
    required String engine,
    required int created,
    required int revision,
    required String state,
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       job = Value(job),
       digest = Value(digest),
       settings = Value(settings),
       engine = Value(engine),
       created = Value(created),
       revision = Value(revision),
       state = Value(state);
  static Insertable<RecognitionJob> custom({
    Expression<String>? workspaceId,
    Expression<String>? job,
    Expression<String>? digest,
    Expression<String>? settings,
    Expression<String>? engine,
    Expression<int>? created,
    Expression<int>? revision,
    Expression<String>? state,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (job != null) 'job': job,
      if (digest != null) 'digest': digest,
      if (settings != null) 'settings': settings,
      if (engine != null) 'engine': engine,
      if (created != null) 'created': created,
      if (revision != null) 'revision': revision,
      if (state != null) 'state': state,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecognitionJobsCompanion copyWith({
    Value<String>? workspaceId,
    Value<String>? job,
    Value<String>? digest,
    Value<String>? settings,
    Value<String>? engine,
    Value<int>? created,
    Value<int>? revision,
    Value<String>? state,
    Value<int>? rowid,
  }) {
    return RecognitionJobsCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      job: job ?? this.job,
      digest: digest ?? this.digest,
      settings: settings ?? this.settings,
      engine: engine ?? this.engine,
      created: created ?? this.created,
      revision: revision ?? this.revision,
      state: state ?? this.state,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (job.present) {
      map['job'] = Variable<String>(job.value);
    }
    if (digest.present) {
      map['digest'] = Variable<String>(digest.value);
    }
    if (settings.present) {
      map['settings'] = Variable<String>(settings.value);
    }
    if (engine.present) {
      map['engine'] = Variable<String>(engine.value);
    }
    if (created.present) {
      map['created'] = Variable<int>(created.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecognitionJobsCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('job: $job, ')
          ..write('digest: $digest, ')
          ..write('settings: $settings, ')
          ..write('engine: $engine, ')
          ..write('created: $created, ')
          ..write('revision: $revision, ')
          ..write('state: $state, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecognitionPagesTable extends RecognitionPages
    with TableInfo<$RecognitionPagesTable, RecognitionPage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecognitionPagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _jobMeta = const VerificationMeta('job');
  @override
  late final GeneratedColumn<String> job = GeneratedColumn<String>(
    'job',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailsMeta = const VerificationMeta(
    'details',
  );
  @override
  late final GeneratedColumn<String> details = GeneratedColumn<String>(
    'details',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _selectedMeta = const VerificationMeta(
    'selected',
  );
  @override
  late final GeneratedColumn<String> selected = GeneratedColumn<String>(
    'selected',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _failureMeta = const VerificationMeta(
    'failure',
  );
  @override
  late final GeneratedColumn<String> failure = GeneratedColumn<String>(
    'failure',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    workspaceId,
    job,
    number,
    mode,
    state,
    details,
    selected,
    reason,
    failure,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recognition_pages';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecognitionPage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('job')) {
      context.handle(
        _jobMeta,
        job.isAcceptableOrUnknown(data['job']!, _jobMeta),
      );
    } else if (isInserting) {
      context.missing(_jobMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('details')) {
      context.handle(
        _detailsMeta,
        details.isAcceptableOrUnknown(data['details']!, _detailsMeta),
      );
    }
    if (data.containsKey('selected')) {
      context.handle(
        _selectedMeta,
        selected.isAcceptableOrUnknown(data['selected']!, _selectedMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('failure')) {
      context.handle(
        _failureMeta,
        failure.isAcceptableOrUnknown(data['failure']!, _failureMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, job, number};
  @override
  RecognitionPage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecognitionPage(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      job: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      details: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}details'],
      ),
      selected: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selected'],
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      failure: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}failure'],
      ),
    );
  }

  @override
  $RecognitionPagesTable createAlias(String alias) {
    return $RecognitionPagesTable(attachedDatabase, alias);
  }
}

class RecognitionPage extends DataClass implements Insertable<RecognitionPage> {
  final String workspaceId;
  final String job;
  final int number;
  final String mode;
  final String state;
  final String? details;
  final String? selected;
  final String? reason;
  final String? failure;
  const RecognitionPage({
    required this.workspaceId,
    required this.job,
    required this.number,
    required this.mode,
    required this.state,
    this.details,
    this.selected,
    this.reason,
    this.failure,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    map['job'] = Variable<String>(job);
    map['number'] = Variable<int>(number);
    map['mode'] = Variable<String>(mode);
    map['state'] = Variable<String>(state);
    if (!nullToAbsent || details != null) {
      map['details'] = Variable<String>(details);
    }
    if (!nullToAbsent || selected != null) {
      map['selected'] = Variable<String>(selected);
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    if (!nullToAbsent || failure != null) {
      map['failure'] = Variable<String>(failure);
    }
    return map;
  }

  RecognitionPagesCompanion toCompanion(bool nullToAbsent) {
    return RecognitionPagesCompanion(
      workspaceId: Value(workspaceId),
      job: Value(job),
      number: Value(number),
      mode: Value(mode),
      state: Value(state),
      details: details == null && nullToAbsent
          ? const Value.absent()
          : Value(details),
      selected: selected == null && nullToAbsent
          ? const Value.absent()
          : Value(selected),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      failure: failure == null && nullToAbsent
          ? const Value.absent()
          : Value(failure),
    );
  }

  factory RecognitionPage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecognitionPage(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      job: serializer.fromJson<String>(json['job']),
      number: serializer.fromJson<int>(json['number']),
      mode: serializer.fromJson<String>(json['mode']),
      state: serializer.fromJson<String>(json['state']),
      details: serializer.fromJson<String?>(json['details']),
      selected: serializer.fromJson<String?>(json['selected']),
      reason: serializer.fromJson<String?>(json['reason']),
      failure: serializer.fromJson<String?>(json['failure']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'job': serializer.toJson<String>(job),
      'number': serializer.toJson<int>(number),
      'mode': serializer.toJson<String>(mode),
      'state': serializer.toJson<String>(state),
      'details': serializer.toJson<String?>(details),
      'selected': serializer.toJson<String?>(selected),
      'reason': serializer.toJson<String?>(reason),
      'failure': serializer.toJson<String?>(failure),
    };
  }

  RecognitionPage copyWith({
    String? workspaceId,
    String? job,
    int? number,
    String? mode,
    String? state,
    Value<String?> details = const Value.absent(),
    Value<String?> selected = const Value.absent(),
    Value<String?> reason = const Value.absent(),
    Value<String?> failure = const Value.absent(),
  }) => RecognitionPage(
    workspaceId: workspaceId ?? this.workspaceId,
    job: job ?? this.job,
    number: number ?? this.number,
    mode: mode ?? this.mode,
    state: state ?? this.state,
    details: details.present ? details.value : this.details,
    selected: selected.present ? selected.value : this.selected,
    reason: reason.present ? reason.value : this.reason,
    failure: failure.present ? failure.value : this.failure,
  );
  RecognitionPage copyWithCompanion(RecognitionPagesCompanion data) {
    return RecognitionPage(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      job: data.job.present ? data.job.value : this.job,
      number: data.number.present ? data.number.value : this.number,
      mode: data.mode.present ? data.mode.value : this.mode,
      state: data.state.present ? data.state.value : this.state,
      details: data.details.present ? data.details.value : this.details,
      selected: data.selected.present ? data.selected.value : this.selected,
      reason: data.reason.present ? data.reason.value : this.reason,
      failure: data.failure.present ? data.failure.value : this.failure,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecognitionPage(')
          ..write('workspaceId: $workspaceId, ')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('mode: $mode, ')
          ..write('state: $state, ')
          ..write('details: $details, ')
          ..write('selected: $selected, ')
          ..write('reason: $reason, ')
          ..write('failure: $failure')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    workspaceId,
    job,
    number,
    mode,
    state,
    details,
    selected,
    reason,
    failure,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecognitionPage &&
          other.workspaceId == this.workspaceId &&
          other.job == this.job &&
          other.number == this.number &&
          other.mode == this.mode &&
          other.state == this.state &&
          other.details == this.details &&
          other.selected == this.selected &&
          other.reason == this.reason &&
          other.failure == this.failure);
}

class RecognitionPagesCompanion extends UpdateCompanion<RecognitionPage> {
  final Value<String> workspaceId;
  final Value<String> job;
  final Value<int> number;
  final Value<String> mode;
  final Value<String> state;
  final Value<String?> details;
  final Value<String?> selected;
  final Value<String?> reason;
  final Value<String?> failure;
  final Value<int> rowid;
  const RecognitionPagesCompanion({
    this.workspaceId = const Value.absent(),
    this.job = const Value.absent(),
    this.number = const Value.absent(),
    this.mode = const Value.absent(),
    this.state = const Value.absent(),
    this.details = const Value.absent(),
    this.selected = const Value.absent(),
    this.reason = const Value.absent(),
    this.failure = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecognitionPagesCompanion.insert({
    required String workspaceId,
    required String job,
    required int number,
    required String mode,
    required String state,
    this.details = const Value.absent(),
    this.selected = const Value.absent(),
    this.reason = const Value.absent(),
    this.failure = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       job = Value(job),
       number = Value(number),
       mode = Value(mode),
       state = Value(state);
  static Insertable<RecognitionPage> custom({
    Expression<String>? workspaceId,
    Expression<String>? job,
    Expression<int>? number,
    Expression<String>? mode,
    Expression<String>? state,
    Expression<String>? details,
    Expression<String>? selected,
    Expression<String>? reason,
    Expression<String>? failure,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (job != null) 'job': job,
      if (number != null) 'number': number,
      if (mode != null) 'mode': mode,
      if (state != null) 'state': state,
      if (details != null) 'details': details,
      if (selected != null) 'selected': selected,
      if (reason != null) 'reason': reason,
      if (failure != null) 'failure': failure,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecognitionPagesCompanion copyWith({
    Value<String>? workspaceId,
    Value<String>? job,
    Value<int>? number,
    Value<String>? mode,
    Value<String>? state,
    Value<String?>? details,
    Value<String?>? selected,
    Value<String?>? reason,
    Value<String?>? failure,
    Value<int>? rowid,
  }) {
    return RecognitionPagesCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      job: job ?? this.job,
      number: number ?? this.number,
      mode: mode ?? this.mode,
      state: state ?? this.state,
      details: details ?? this.details,
      selected: selected ?? this.selected,
      reason: reason ?? this.reason,
      failure: failure ?? this.failure,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (job.present) {
      map['job'] = Variable<String>(job.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (details.present) {
      map['details'] = Variable<String>(details.value);
    }
    if (selected.present) {
      map['selected'] = Variable<String>(selected.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (failure.present) {
      map['failure'] = Variable<String>(failure.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecognitionPagesCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('mode: $mode, ')
          ..write('state: $state, ')
          ..write('details: $details, ')
          ..write('selected: $selected, ')
          ..write('reason: $reason, ')
          ..write('failure: $failure, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PagePublicationsTable extends PagePublications
    with TableInfo<$PagePublicationsTable, PagePublication> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PagePublicationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<String> active = GeneratedColumn<String>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pendingMeta = const VerificationMeta(
    'pending',
  );
  @override
  late final GeneratedColumn<String> pending = GeneratedColumn<String>(
    'pending',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [workspaceId, number, active, pending];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'page_publications';
  @override
  VerificationContext validateIntegrity(
    Insertable<PagePublication> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    } else if (isInserting) {
      context.missing(_activeMeta);
    }
    if (data.containsKey('pending')) {
      context.handle(
        _pendingMeta,
        pending.isAcceptableOrUnknown(data['pending']!, _pendingMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, number};
  @override
  PagePublication map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PagePublication(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active'],
      )!,
      pending: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pending'],
      ),
    );
  }

  @override
  $PagePublicationsTable createAlias(String alias) {
    return $PagePublicationsTable(attachedDatabase, alias);
  }
}

class PagePublication extends DataClass implements Insertable<PagePublication> {
  final String workspaceId;
  final int number;
  final String active;
  final String? pending;
  const PagePublication({
    required this.workspaceId,
    required this.number,
    required this.active,
    this.pending,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    map['number'] = Variable<int>(number);
    map['active'] = Variable<String>(active);
    if (!nullToAbsent || pending != null) {
      map['pending'] = Variable<String>(pending);
    }
    return map;
  }

  PagePublicationsCompanion toCompanion(bool nullToAbsent) {
    return PagePublicationsCompanion(
      workspaceId: Value(workspaceId),
      number: Value(number),
      active: Value(active),
      pending: pending == null && nullToAbsent
          ? const Value.absent()
          : Value(pending),
    );
  }

  factory PagePublication.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PagePublication(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      number: serializer.fromJson<int>(json['number']),
      active: serializer.fromJson<String>(json['active']),
      pending: serializer.fromJson<String?>(json['pending']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'number': serializer.toJson<int>(number),
      'active': serializer.toJson<String>(active),
      'pending': serializer.toJson<String?>(pending),
    };
  }

  PagePublication copyWith({
    String? workspaceId,
    int? number,
    String? active,
    Value<String?> pending = const Value.absent(),
  }) => PagePublication(
    workspaceId: workspaceId ?? this.workspaceId,
    number: number ?? this.number,
    active: active ?? this.active,
    pending: pending.present ? pending.value : this.pending,
  );
  PagePublication copyWithCompanion(PagePublicationsCompanion data) {
    return PagePublication(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      number: data.number.present ? data.number.value : this.number,
      active: data.active.present ? data.active.value : this.active,
      pending: data.pending.present ? data.pending.value : this.pending,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PagePublication(')
          ..write('workspaceId: $workspaceId, ')
          ..write('number: $number, ')
          ..write('active: $active, ')
          ..write('pending: $pending')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(workspaceId, number, active, pending);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PagePublication &&
          other.workspaceId == this.workspaceId &&
          other.number == this.number &&
          other.active == this.active &&
          other.pending == this.pending);
}

class PagePublicationsCompanion extends UpdateCompanion<PagePublication> {
  final Value<String> workspaceId;
  final Value<int> number;
  final Value<String> active;
  final Value<String?> pending;
  final Value<int> rowid;
  const PagePublicationsCompanion({
    this.workspaceId = const Value.absent(),
    this.number = const Value.absent(),
    this.active = const Value.absent(),
    this.pending = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PagePublicationsCompanion.insert({
    required String workspaceId,
    required int number,
    required String active,
    this.pending = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       number = Value(number),
       active = Value(active);
  static Insertable<PagePublication> custom({
    Expression<String>? workspaceId,
    Expression<int>? number,
    Expression<String>? active,
    Expression<String>? pending,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (number != null) 'number': number,
      if (active != null) 'active': active,
      if (pending != null) 'pending': pending,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PagePublicationsCompanion copyWith({
    Value<String>? workspaceId,
    Value<int>? number,
    Value<String>? active,
    Value<String?>? pending,
    Value<int>? rowid,
  }) {
    return PagePublicationsCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      number: number ?? this.number,
      active: active ?? this.active,
      pending: pending ?? this.pending,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (active.present) {
      map['active'] = Variable<String>(active.value);
    }
    if (pending.present) {
      map['pending'] = Variable<String>(pending.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PagePublicationsCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('number: $number, ')
          ..write('active: $active, ')
          ..write('pending: $pending, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecognitionCacheTable extends RecognitionCache
    with TableInfo<$RecognitionCacheTable, RecognitionCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecognitionCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rawMeta = const VerificationMeta('raw');
  @override
  late final GeneratedColumn<String> raw = GeneratedColumn<String>(
    'raw',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checksumMeta = const VerificationMeta(
    'checksum',
  );
  @override
  late final GeneratedColumn<String> checksum = GeneratedColumn<String>(
    'checksum',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    workspaceId,
    fingerprint,
    raw,
    checksum,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recognition_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecognitionCacheData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fingerprintMeta);
    }
    if (data.containsKey('raw')) {
      context.handle(
        _rawMeta,
        raw.isAcceptableOrUnknown(data['raw']!, _rawMeta),
      );
    } else if (isInserting) {
      context.missing(_rawMeta);
    }
    if (data.containsKey('checksum')) {
      context.handle(
        _checksumMeta,
        checksum.isAcceptableOrUnknown(data['checksum']!, _checksumMeta),
      );
    } else if (isInserting) {
      context.missing(_checksumMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, fingerprint};
  @override
  RecognitionCacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecognitionCacheData(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      )!,
      raw: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw'],
      )!,
      checksum: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checksum'],
      )!,
    );
  }

  @override
  $RecognitionCacheTable createAlias(String alias) {
    return $RecognitionCacheTable(attachedDatabase, alias);
  }
}

class RecognitionCacheData extends DataClass
    implements Insertable<RecognitionCacheData> {
  final String workspaceId;
  final String fingerprint;
  final String raw;
  final String checksum;
  const RecognitionCacheData({
    required this.workspaceId,
    required this.fingerprint,
    required this.raw,
    required this.checksum,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    map['fingerprint'] = Variable<String>(fingerprint);
    map['raw'] = Variable<String>(raw);
    map['checksum'] = Variable<String>(checksum);
    return map;
  }

  RecognitionCacheCompanion toCompanion(bool nullToAbsent) {
    return RecognitionCacheCompanion(
      workspaceId: Value(workspaceId),
      fingerprint: Value(fingerprint),
      raw: Value(raw),
      checksum: Value(checksum),
    );
  }

  factory RecognitionCacheData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecognitionCacheData(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      fingerprint: serializer.fromJson<String>(json['fingerprint']),
      raw: serializer.fromJson<String>(json['raw']),
      checksum: serializer.fromJson<String>(json['checksum']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'fingerprint': serializer.toJson<String>(fingerprint),
      'raw': serializer.toJson<String>(raw),
      'checksum': serializer.toJson<String>(checksum),
    };
  }

  RecognitionCacheData copyWith({
    String? workspaceId,
    String? fingerprint,
    String? raw,
    String? checksum,
  }) => RecognitionCacheData(
    workspaceId: workspaceId ?? this.workspaceId,
    fingerprint: fingerprint ?? this.fingerprint,
    raw: raw ?? this.raw,
    checksum: checksum ?? this.checksum,
  );
  RecognitionCacheData copyWithCompanion(RecognitionCacheCompanion data) {
    return RecognitionCacheData(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
      raw: data.raw.present ? data.raw.value : this.raw,
      checksum: data.checksum.present ? data.checksum.value : this.checksum,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecognitionCacheData(')
          ..write('workspaceId: $workspaceId, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('raw: $raw, ')
          ..write('checksum: $checksum')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(workspaceId, fingerprint, raw, checksum);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecognitionCacheData &&
          other.workspaceId == this.workspaceId &&
          other.fingerprint == this.fingerprint &&
          other.raw == this.raw &&
          other.checksum == this.checksum);
}

class RecognitionCacheCompanion extends UpdateCompanion<RecognitionCacheData> {
  final Value<String> workspaceId;
  final Value<String> fingerprint;
  final Value<String> raw;
  final Value<String> checksum;
  final Value<int> rowid;
  const RecognitionCacheCompanion({
    this.workspaceId = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.raw = const Value.absent(),
    this.checksum = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecognitionCacheCompanion.insert({
    required String workspaceId,
    required String fingerprint,
    required String raw,
    required String checksum,
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       fingerprint = Value(fingerprint),
       raw = Value(raw),
       checksum = Value(checksum);
  static Insertable<RecognitionCacheData> custom({
    Expression<String>? workspaceId,
    Expression<String>? fingerprint,
    Expression<String>? raw,
    Expression<String>? checksum,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (raw != null) 'raw': raw,
      if (checksum != null) 'checksum': checksum,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecognitionCacheCompanion copyWith({
    Value<String>? workspaceId,
    Value<String>? fingerprint,
    Value<String>? raw,
    Value<String>? checksum,
    Value<int>? rowid,
  }) {
    return RecognitionCacheCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      fingerprint: fingerprint ?? this.fingerprint,
      raw: raw ?? this.raw,
      checksum: checksum ?? this.checksum,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (raw.present) {
      map['raw'] = Variable<String>(raw.value);
    }
    if (checksum.present) {
      map['checksum'] = Variable<String>(checksum.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecognitionCacheCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('raw: $raw, ')
          ..write('checksum: $checksum, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecognitionFontTrialsTable extends RecognitionFontTrials
    with TableInfo<$RecognitionFontTrialsTable, RecognitionFontTrial> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecognitionFontTrialsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _jobMeta = const VerificationMeta('job');
  @override
  late final GeneratedColumn<String> job = GeneratedColumn<String>(
    'job',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elementMeta = const VerificationMeta(
    'element',
  );
  @override
  late final GeneratedColumn<String> element = GeneratedColumn<String>(
    'element',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    job,
    number,
    element,
    payload,
    workspaceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recognition_font_trials';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecognitionFontTrial> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('job')) {
      context.handle(
        _jobMeta,
        job.isAcceptableOrUnknown(data['job']!, _jobMeta),
      );
    } else if (isInserting) {
      context.missing(_jobMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('element')) {
      context.handle(
        _elementMeta,
        element.isAcceptableOrUnknown(data['element']!, _elementMeta),
      );
    } else if (isInserting) {
      context.missing(_elementMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, job, number, element};
  @override
  RecognitionFontTrial map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecognitionFontTrial(
      job: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      element: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}element'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
    );
  }

  @override
  $RecognitionFontTrialsTable createAlias(String alias) {
    return $RecognitionFontTrialsTable(attachedDatabase, alias);
  }
}

class RecognitionFontTrial extends DataClass
    implements Insertable<RecognitionFontTrial> {
  final String job;
  final int number;
  final String element;
  final String payload;
  final String workspaceId;
  const RecognitionFontTrial({
    required this.job,
    required this.number,
    required this.element,
    required this.payload,
    required this.workspaceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['job'] = Variable<String>(job);
    map['number'] = Variable<int>(number);
    map['element'] = Variable<String>(element);
    map['payload'] = Variable<String>(payload);
    map['workspace_id'] = Variable<String>(workspaceId);
    return map;
  }

  RecognitionFontTrialsCompanion toCompanion(bool nullToAbsent) {
    return RecognitionFontTrialsCompanion(
      job: Value(job),
      number: Value(number),
      element: Value(element),
      payload: Value(payload),
      workspaceId: Value(workspaceId),
    );
  }

  factory RecognitionFontTrial.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecognitionFontTrial(
      job: serializer.fromJson<String>(json['job']),
      number: serializer.fromJson<int>(json['number']),
      element: serializer.fromJson<String>(json['element']),
      payload: serializer.fromJson<String>(json['payload']),
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'job': serializer.toJson<String>(job),
      'number': serializer.toJson<int>(number),
      'element': serializer.toJson<String>(element),
      'payload': serializer.toJson<String>(payload),
      'workspaceId': serializer.toJson<String>(workspaceId),
    };
  }

  RecognitionFontTrial copyWith({
    String? job,
    int? number,
    String? element,
    String? payload,
    String? workspaceId,
  }) => RecognitionFontTrial(
    job: job ?? this.job,
    number: number ?? this.number,
    element: element ?? this.element,
    payload: payload ?? this.payload,
    workspaceId: workspaceId ?? this.workspaceId,
  );
  RecognitionFontTrial copyWithCompanion(RecognitionFontTrialsCompanion data) {
    return RecognitionFontTrial(
      job: data.job.present ? data.job.value : this.job,
      number: data.number.present ? data.number.value : this.number,
      element: data.element.present ? data.element.value : this.element,
      payload: data.payload.present ? data.payload.value : this.payload,
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecognitionFontTrial(')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('workspaceId: $workspaceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(job, number, element, payload, workspaceId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecognitionFontTrial &&
          other.job == this.job &&
          other.number == this.number &&
          other.element == this.element &&
          other.payload == this.payload &&
          other.workspaceId == this.workspaceId);
}

class RecognitionFontTrialsCompanion
    extends UpdateCompanion<RecognitionFontTrial> {
  final Value<String> job;
  final Value<int> number;
  final Value<String> element;
  final Value<String> payload;
  final Value<String> workspaceId;
  final Value<int> rowid;
  const RecognitionFontTrialsCompanion({
    this.job = const Value.absent(),
    this.number = const Value.absent(),
    this.element = const Value.absent(),
    this.payload = const Value.absent(),
    this.workspaceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecognitionFontTrialsCompanion.insert({
    required String job,
    required int number,
    required String element,
    required String payload,
    required String workspaceId,
    this.rowid = const Value.absent(),
  }) : job = Value(job),
       number = Value(number),
       element = Value(element),
       payload = Value(payload),
       workspaceId = Value(workspaceId);
  static Insertable<RecognitionFontTrial> custom({
    Expression<String>? job,
    Expression<int>? number,
    Expression<String>? element,
    Expression<String>? payload,
    Expression<String>? workspaceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (job != null) 'job': job,
      if (number != null) 'number': number,
      if (element != null) 'element': element,
      if (payload != null) 'payload': payload,
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecognitionFontTrialsCompanion copyWith({
    Value<String>? job,
    Value<int>? number,
    Value<String>? element,
    Value<String>? payload,
    Value<String>? workspaceId,
    Value<int>? rowid,
  }) {
    return RecognitionFontTrialsCompanion(
      job: job ?? this.job,
      number: number ?? this.number,
      element: element ?? this.element,
      payload: payload ?? this.payload,
      workspaceId: workspaceId ?? this.workspaceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (job.present) {
      map['job'] = Variable<String>(job.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (element.present) {
      map['element'] = Variable<String>(element.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecognitionFontTrialsCompanion(')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SystemsTable extends Systems with TableInfo<$SystemsTable, System> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SystemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _jobMeta = const VerificationMeta('job');
  @override
  late final GeneratedColumn<String> job = GeneratedColumn<String>(
    'job',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elementMeta = const VerificationMeta(
    'element',
  );
  @override
  late final GeneratedColumn<String> element = GeneratedColumn<String>(
    'element',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    job,
    number,
    element,
    payload,
    workspaceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'systems';
  @override
  VerificationContext validateIntegrity(
    Insertable<System> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('job')) {
      context.handle(
        _jobMeta,
        job.isAcceptableOrUnknown(data['job']!, _jobMeta),
      );
    } else if (isInserting) {
      context.missing(_jobMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('element')) {
      context.handle(
        _elementMeta,
        element.isAcceptableOrUnknown(data['element']!, _elementMeta),
      );
    } else if (isInserting) {
      context.missing(_elementMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, job, number, element};
  @override
  System map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return System(
      job: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      element: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}element'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
    );
  }

  @override
  $SystemsTable createAlias(String alias) {
    return $SystemsTable(attachedDatabase, alias);
  }
}

class System extends DataClass implements Insertable<System> {
  final String job;
  final int number;
  final String element;
  final String payload;
  final String workspaceId;
  const System({
    required this.job,
    required this.number,
    required this.element,
    required this.payload,
    required this.workspaceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['job'] = Variable<String>(job);
    map['number'] = Variable<int>(number);
    map['element'] = Variable<String>(element);
    map['payload'] = Variable<String>(payload);
    map['workspace_id'] = Variable<String>(workspaceId);
    return map;
  }

  SystemsCompanion toCompanion(bool nullToAbsent) {
    return SystemsCompanion(
      job: Value(job),
      number: Value(number),
      element: Value(element),
      payload: Value(payload),
      workspaceId: Value(workspaceId),
    );
  }

  factory System.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return System(
      job: serializer.fromJson<String>(json['job']),
      number: serializer.fromJson<int>(json['number']),
      element: serializer.fromJson<String>(json['element']),
      payload: serializer.fromJson<String>(json['payload']),
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'job': serializer.toJson<String>(job),
      'number': serializer.toJson<int>(number),
      'element': serializer.toJson<String>(element),
      'payload': serializer.toJson<String>(payload),
      'workspaceId': serializer.toJson<String>(workspaceId),
    };
  }

  System copyWith({
    String? job,
    int? number,
    String? element,
    String? payload,
    String? workspaceId,
  }) => System(
    job: job ?? this.job,
    number: number ?? this.number,
    element: element ?? this.element,
    payload: payload ?? this.payload,
    workspaceId: workspaceId ?? this.workspaceId,
  );
  System copyWithCompanion(SystemsCompanion data) {
    return System(
      job: data.job.present ? data.job.value : this.job,
      number: data.number.present ? data.number.value : this.number,
      element: data.element.present ? data.element.value : this.element,
      payload: data.payload.present ? data.payload.value : this.payload,
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('System(')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('workspaceId: $workspaceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(job, number, element, payload, workspaceId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is System &&
          other.job == this.job &&
          other.number == this.number &&
          other.element == this.element &&
          other.payload == this.payload &&
          other.workspaceId == this.workspaceId);
}

class SystemsCompanion extends UpdateCompanion<System> {
  final Value<String> job;
  final Value<int> number;
  final Value<String> element;
  final Value<String> payload;
  final Value<String> workspaceId;
  final Value<int> rowid;
  const SystemsCompanion({
    this.job = const Value.absent(),
    this.number = const Value.absent(),
    this.element = const Value.absent(),
    this.payload = const Value.absent(),
    this.workspaceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SystemsCompanion.insert({
    required String job,
    required int number,
    required String element,
    required String payload,
    required String workspaceId,
    this.rowid = const Value.absent(),
  }) : job = Value(job),
       number = Value(number),
       element = Value(element),
       payload = Value(payload),
       workspaceId = Value(workspaceId);
  static Insertable<System> custom({
    Expression<String>? job,
    Expression<int>? number,
    Expression<String>? element,
    Expression<String>? payload,
    Expression<String>? workspaceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (job != null) 'job': job,
      if (number != null) 'number': number,
      if (element != null) 'element': element,
      if (payload != null) 'payload': payload,
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SystemsCompanion copyWith({
    Value<String>? job,
    Value<int>? number,
    Value<String>? element,
    Value<String>? payload,
    Value<String>? workspaceId,
    Value<int>? rowid,
  }) {
    return SystemsCompanion(
      job: job ?? this.job,
      number: number ?? this.number,
      element: element ?? this.element,
      payload: payload ?? this.payload,
      workspaceId: workspaceId ?? this.workspaceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (job.present) {
      map['job'] = Variable<String>(job.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (element.present) {
      map['element'] = Variable<String>(element.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SystemsCompanion(')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StavesTable extends Staves with TableInfo<$StavesTable, Stave> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StavesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _jobMeta = const VerificationMeta('job');
  @override
  late final GeneratedColumn<String> job = GeneratedColumn<String>(
    'job',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elementMeta = const VerificationMeta(
    'element',
  );
  @override
  late final GeneratedColumn<String> element = GeneratedColumn<String>(
    'element',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    job,
    number,
    element,
    payload,
    workspaceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'staves';
  @override
  VerificationContext validateIntegrity(
    Insertable<Stave> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('job')) {
      context.handle(
        _jobMeta,
        job.isAcceptableOrUnknown(data['job']!, _jobMeta),
      );
    } else if (isInserting) {
      context.missing(_jobMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('element')) {
      context.handle(
        _elementMeta,
        element.isAcceptableOrUnknown(data['element']!, _elementMeta),
      );
    } else if (isInserting) {
      context.missing(_elementMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, job, number, element};
  @override
  Stave map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Stave(
      job: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      element: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}element'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
    );
  }

  @override
  $StavesTable createAlias(String alias) {
    return $StavesTable(attachedDatabase, alias);
  }
}

class Stave extends DataClass implements Insertable<Stave> {
  final String job;
  final int number;
  final String element;
  final String payload;
  final String workspaceId;
  const Stave({
    required this.job,
    required this.number,
    required this.element,
    required this.payload,
    required this.workspaceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['job'] = Variable<String>(job);
    map['number'] = Variable<int>(number);
    map['element'] = Variable<String>(element);
    map['payload'] = Variable<String>(payload);
    map['workspace_id'] = Variable<String>(workspaceId);
    return map;
  }

  StavesCompanion toCompanion(bool nullToAbsent) {
    return StavesCompanion(
      job: Value(job),
      number: Value(number),
      element: Value(element),
      payload: Value(payload),
      workspaceId: Value(workspaceId),
    );
  }

  factory Stave.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Stave(
      job: serializer.fromJson<String>(json['job']),
      number: serializer.fromJson<int>(json['number']),
      element: serializer.fromJson<String>(json['element']),
      payload: serializer.fromJson<String>(json['payload']),
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'job': serializer.toJson<String>(job),
      'number': serializer.toJson<int>(number),
      'element': serializer.toJson<String>(element),
      'payload': serializer.toJson<String>(payload),
      'workspaceId': serializer.toJson<String>(workspaceId),
    };
  }

  Stave copyWith({
    String? job,
    int? number,
    String? element,
    String? payload,
    String? workspaceId,
  }) => Stave(
    job: job ?? this.job,
    number: number ?? this.number,
    element: element ?? this.element,
    payload: payload ?? this.payload,
    workspaceId: workspaceId ?? this.workspaceId,
  );
  Stave copyWithCompanion(StavesCompanion data) {
    return Stave(
      job: data.job.present ? data.job.value : this.job,
      number: data.number.present ? data.number.value : this.number,
      element: data.element.present ? data.element.value : this.element,
      payload: data.payload.present ? data.payload.value : this.payload,
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Stave(')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('workspaceId: $workspaceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(job, number, element, payload, workspaceId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Stave &&
          other.job == this.job &&
          other.number == this.number &&
          other.element == this.element &&
          other.payload == this.payload &&
          other.workspaceId == this.workspaceId);
}

class StavesCompanion extends UpdateCompanion<Stave> {
  final Value<String> job;
  final Value<int> number;
  final Value<String> element;
  final Value<String> payload;
  final Value<String> workspaceId;
  final Value<int> rowid;
  const StavesCompanion({
    this.job = const Value.absent(),
    this.number = const Value.absent(),
    this.element = const Value.absent(),
    this.payload = const Value.absent(),
    this.workspaceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StavesCompanion.insert({
    required String job,
    required int number,
    required String element,
    required String payload,
    required String workspaceId,
    this.rowid = const Value.absent(),
  }) : job = Value(job),
       number = Value(number),
       element = Value(element),
       payload = Value(payload),
       workspaceId = Value(workspaceId);
  static Insertable<Stave> custom({
    Expression<String>? job,
    Expression<int>? number,
    Expression<String>? element,
    Expression<String>? payload,
    Expression<String>? workspaceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (job != null) 'job': job,
      if (number != null) 'number': number,
      if (element != null) 'element': element,
      if (payload != null) 'payload': payload,
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StavesCompanion copyWith({
    Value<String>? job,
    Value<int>? number,
    Value<String>? element,
    Value<String>? payload,
    Value<String>? workspaceId,
    Value<int>? rowid,
  }) {
    return StavesCompanion(
      job: job ?? this.job,
      number: number ?? this.number,
      element: element ?? this.element,
      payload: payload ?? this.payload,
      workspaceId: workspaceId ?? this.workspaceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (job.present) {
      map['job'] = Variable<String>(job.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (element.present) {
      map['element'] = Variable<String>(element.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StavesCompanion(')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MeasuresTable extends Measures with TableInfo<$MeasuresTable, Measure> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MeasuresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _jobMeta = const VerificationMeta('job');
  @override
  late final GeneratedColumn<String> job = GeneratedColumn<String>(
    'job',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elementMeta = const VerificationMeta(
    'element',
  );
  @override
  late final GeneratedColumn<String> element = GeneratedColumn<String>(
    'element',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    job,
    number,
    element,
    payload,
    workspaceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'measures';
  @override
  VerificationContext validateIntegrity(
    Insertable<Measure> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('job')) {
      context.handle(
        _jobMeta,
        job.isAcceptableOrUnknown(data['job']!, _jobMeta),
      );
    } else if (isInserting) {
      context.missing(_jobMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('element')) {
      context.handle(
        _elementMeta,
        element.isAcceptableOrUnknown(data['element']!, _elementMeta),
      );
    } else if (isInserting) {
      context.missing(_elementMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, job, number, element};
  @override
  Measure map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Measure(
      job: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      element: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}element'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
    );
  }

  @override
  $MeasuresTable createAlias(String alias) {
    return $MeasuresTable(attachedDatabase, alias);
  }
}

class Measure extends DataClass implements Insertable<Measure> {
  final String job;
  final int number;
  final String element;
  final String payload;
  final String workspaceId;
  const Measure({
    required this.job,
    required this.number,
    required this.element,
    required this.payload,
    required this.workspaceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['job'] = Variable<String>(job);
    map['number'] = Variable<int>(number);
    map['element'] = Variable<String>(element);
    map['payload'] = Variable<String>(payload);
    map['workspace_id'] = Variable<String>(workspaceId);
    return map;
  }

  MeasuresCompanion toCompanion(bool nullToAbsent) {
    return MeasuresCompanion(
      job: Value(job),
      number: Value(number),
      element: Value(element),
      payload: Value(payload),
      workspaceId: Value(workspaceId),
    );
  }

  factory Measure.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Measure(
      job: serializer.fromJson<String>(json['job']),
      number: serializer.fromJson<int>(json['number']),
      element: serializer.fromJson<String>(json['element']),
      payload: serializer.fromJson<String>(json['payload']),
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'job': serializer.toJson<String>(job),
      'number': serializer.toJson<int>(number),
      'element': serializer.toJson<String>(element),
      'payload': serializer.toJson<String>(payload),
      'workspaceId': serializer.toJson<String>(workspaceId),
    };
  }

  Measure copyWith({
    String? job,
    int? number,
    String? element,
    String? payload,
    String? workspaceId,
  }) => Measure(
    job: job ?? this.job,
    number: number ?? this.number,
    element: element ?? this.element,
    payload: payload ?? this.payload,
    workspaceId: workspaceId ?? this.workspaceId,
  );
  Measure copyWithCompanion(MeasuresCompanion data) {
    return Measure(
      job: data.job.present ? data.job.value : this.job,
      number: data.number.present ? data.number.value : this.number,
      element: data.element.present ? data.element.value : this.element,
      payload: data.payload.present ? data.payload.value : this.payload,
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Measure(')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('workspaceId: $workspaceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(job, number, element, payload, workspaceId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Measure &&
          other.job == this.job &&
          other.number == this.number &&
          other.element == this.element &&
          other.payload == this.payload &&
          other.workspaceId == this.workspaceId);
}

class MeasuresCompanion extends UpdateCompanion<Measure> {
  final Value<String> job;
  final Value<int> number;
  final Value<String> element;
  final Value<String> payload;
  final Value<String> workspaceId;
  final Value<int> rowid;
  const MeasuresCompanion({
    this.job = const Value.absent(),
    this.number = const Value.absent(),
    this.element = const Value.absent(),
    this.payload = const Value.absent(),
    this.workspaceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MeasuresCompanion.insert({
    required String job,
    required int number,
    required String element,
    required String payload,
    required String workspaceId,
    this.rowid = const Value.absent(),
  }) : job = Value(job),
       number = Value(number),
       element = Value(element),
       payload = Value(payload),
       workspaceId = Value(workspaceId);
  static Insertable<Measure> custom({
    Expression<String>? job,
    Expression<int>? number,
    Expression<String>? element,
    Expression<String>? payload,
    Expression<String>? workspaceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (job != null) 'job': job,
      if (number != null) 'number': number,
      if (element != null) 'element': element,
      if (payload != null) 'payload': payload,
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MeasuresCompanion copyWith({
    Value<String>? job,
    Value<int>? number,
    Value<String>? element,
    Value<String>? payload,
    Value<String>? workspaceId,
    Value<int>? rowid,
  }) {
    return MeasuresCompanion(
      job: job ?? this.job,
      number: number ?? this.number,
      element: element ?? this.element,
      payload: payload ?? this.payload,
      workspaceId: workspaceId ?? this.workspaceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (job.present) {
      map['job'] = Variable<String>(job.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (element.present) {
      map['element'] = Variable<String>(element.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MeasuresCompanion(')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChordsTable extends Chords with TableInfo<$ChordsTable, Chord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _jobMeta = const VerificationMeta('job');
  @override
  late final GeneratedColumn<String> job = GeneratedColumn<String>(
    'job',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elementMeta = const VerificationMeta(
    'element',
  );
  @override
  late final GeneratedColumn<String> element = GeneratedColumn<String>(
    'element',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    job,
    number,
    element,
    payload,
    workspaceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chords';
  @override
  VerificationContext validateIntegrity(
    Insertable<Chord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('job')) {
      context.handle(
        _jobMeta,
        job.isAcceptableOrUnknown(data['job']!, _jobMeta),
      );
    } else if (isInserting) {
      context.missing(_jobMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('element')) {
      context.handle(
        _elementMeta,
        element.isAcceptableOrUnknown(data['element']!, _elementMeta),
      );
    } else if (isInserting) {
      context.missing(_elementMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, job, number, element};
  @override
  Chord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Chord(
      job: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      element: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}element'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
    );
  }

  @override
  $ChordsTable createAlias(String alias) {
    return $ChordsTable(attachedDatabase, alias);
  }
}

class Chord extends DataClass implements Insertable<Chord> {
  final String job;
  final int number;
  final String element;
  final String payload;
  final String workspaceId;
  const Chord({
    required this.job,
    required this.number,
    required this.element,
    required this.payload,
    required this.workspaceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['job'] = Variable<String>(job);
    map['number'] = Variable<int>(number);
    map['element'] = Variable<String>(element);
    map['payload'] = Variable<String>(payload);
    map['workspace_id'] = Variable<String>(workspaceId);
    return map;
  }

  ChordsCompanion toCompanion(bool nullToAbsent) {
    return ChordsCompanion(
      job: Value(job),
      number: Value(number),
      element: Value(element),
      payload: Value(payload),
      workspaceId: Value(workspaceId),
    );
  }

  factory Chord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Chord(
      job: serializer.fromJson<String>(json['job']),
      number: serializer.fromJson<int>(json['number']),
      element: serializer.fromJson<String>(json['element']),
      payload: serializer.fromJson<String>(json['payload']),
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'job': serializer.toJson<String>(job),
      'number': serializer.toJson<int>(number),
      'element': serializer.toJson<String>(element),
      'payload': serializer.toJson<String>(payload),
      'workspaceId': serializer.toJson<String>(workspaceId),
    };
  }

  Chord copyWith({
    String? job,
    int? number,
    String? element,
    String? payload,
    String? workspaceId,
  }) => Chord(
    job: job ?? this.job,
    number: number ?? this.number,
    element: element ?? this.element,
    payload: payload ?? this.payload,
    workspaceId: workspaceId ?? this.workspaceId,
  );
  Chord copyWithCompanion(ChordsCompanion data) {
    return Chord(
      job: data.job.present ? data.job.value : this.job,
      number: data.number.present ? data.number.value : this.number,
      element: data.element.present ? data.element.value : this.element,
      payload: data.payload.present ? data.payload.value : this.payload,
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Chord(')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('workspaceId: $workspaceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(job, number, element, payload, workspaceId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Chord &&
          other.job == this.job &&
          other.number == this.number &&
          other.element == this.element &&
          other.payload == this.payload &&
          other.workspaceId == this.workspaceId);
}

class ChordsCompanion extends UpdateCompanion<Chord> {
  final Value<String> job;
  final Value<int> number;
  final Value<String> element;
  final Value<String> payload;
  final Value<String> workspaceId;
  final Value<int> rowid;
  const ChordsCompanion({
    this.job = const Value.absent(),
    this.number = const Value.absent(),
    this.element = const Value.absent(),
    this.payload = const Value.absent(),
    this.workspaceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChordsCompanion.insert({
    required String job,
    required int number,
    required String element,
    required String payload,
    required String workspaceId,
    this.rowid = const Value.absent(),
  }) : job = Value(job),
       number = Value(number),
       element = Value(element),
       payload = Value(payload),
       workspaceId = Value(workspaceId);
  static Insertable<Chord> custom({
    Expression<String>? job,
    Expression<int>? number,
    Expression<String>? element,
    Expression<String>? payload,
    Expression<String>? workspaceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (job != null) 'job': job,
      if (number != null) 'number': number,
      if (element != null) 'element': element,
      if (payload != null) 'payload': payload,
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChordsCompanion copyWith({
    Value<String>? job,
    Value<int>? number,
    Value<String>? element,
    Value<String>? payload,
    Value<String>? workspaceId,
    Value<int>? rowid,
  }) {
    return ChordsCompanion(
      job: job ?? this.job,
      number: number ?? this.number,
      element: element ?? this.element,
      payload: payload ?? this.payload,
      workspaceId: workspaceId ?? this.workspaceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (job.present) {
      map['job'] = Variable<String>(job.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (element.present) {
      map['element'] = Variable<String>(element.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChordsCompanion(')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotesTable extends Notes with TableInfo<$NotesTable, Note> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _jobMeta = const VerificationMeta('job');
  @override
  late final GeneratedColumn<String> job = GeneratedColumn<String>(
    'job',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elementMeta = const VerificationMeta(
    'element',
  );
  @override
  late final GeneratedColumn<String> element = GeneratedColumn<String>(
    'element',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    job,
    number,
    element,
    payload,
    workspaceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Note> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('job')) {
      context.handle(
        _jobMeta,
        job.isAcceptableOrUnknown(data['job']!, _jobMeta),
      );
    } else if (isInserting) {
      context.missing(_jobMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('element')) {
      context.handle(
        _elementMeta,
        element.isAcceptableOrUnknown(data['element']!, _elementMeta),
      );
    } else if (isInserting) {
      context.missing(_elementMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, job, number, element};
  @override
  Note map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Note(
      job: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      element: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}element'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
    );
  }

  @override
  $NotesTable createAlias(String alias) {
    return $NotesTable(attachedDatabase, alias);
  }
}

class Note extends DataClass implements Insertable<Note> {
  final String job;
  final int number;
  final String element;
  final String payload;
  final String workspaceId;
  const Note({
    required this.job,
    required this.number,
    required this.element,
    required this.payload,
    required this.workspaceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['job'] = Variable<String>(job);
    map['number'] = Variable<int>(number);
    map['element'] = Variable<String>(element);
    map['payload'] = Variable<String>(payload);
    map['workspace_id'] = Variable<String>(workspaceId);
    return map;
  }

  NotesCompanion toCompanion(bool nullToAbsent) {
    return NotesCompanion(
      job: Value(job),
      number: Value(number),
      element: Value(element),
      payload: Value(payload),
      workspaceId: Value(workspaceId),
    );
  }

  factory Note.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Note(
      job: serializer.fromJson<String>(json['job']),
      number: serializer.fromJson<int>(json['number']),
      element: serializer.fromJson<String>(json['element']),
      payload: serializer.fromJson<String>(json['payload']),
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'job': serializer.toJson<String>(job),
      'number': serializer.toJson<int>(number),
      'element': serializer.toJson<String>(element),
      'payload': serializer.toJson<String>(payload),
      'workspaceId': serializer.toJson<String>(workspaceId),
    };
  }

  Note copyWith({
    String? job,
    int? number,
    String? element,
    String? payload,
    String? workspaceId,
  }) => Note(
    job: job ?? this.job,
    number: number ?? this.number,
    element: element ?? this.element,
    payload: payload ?? this.payload,
    workspaceId: workspaceId ?? this.workspaceId,
  );
  Note copyWithCompanion(NotesCompanion data) {
    return Note(
      job: data.job.present ? data.job.value : this.job,
      number: data.number.present ? data.number.value : this.number,
      element: data.element.present ? data.element.value : this.element,
      payload: data.payload.present ? data.payload.value : this.payload,
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Note(')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('workspaceId: $workspaceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(job, number, element, payload, workspaceId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Note &&
          other.job == this.job &&
          other.number == this.number &&
          other.element == this.element &&
          other.payload == this.payload &&
          other.workspaceId == this.workspaceId);
}

class NotesCompanion extends UpdateCompanion<Note> {
  final Value<String> job;
  final Value<int> number;
  final Value<String> element;
  final Value<String> payload;
  final Value<String> workspaceId;
  final Value<int> rowid;
  const NotesCompanion({
    this.job = const Value.absent(),
    this.number = const Value.absent(),
    this.element = const Value.absent(),
    this.payload = const Value.absent(),
    this.workspaceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotesCompanion.insert({
    required String job,
    required int number,
    required String element,
    required String payload,
    required String workspaceId,
    this.rowid = const Value.absent(),
  }) : job = Value(job),
       number = Value(number),
       element = Value(element),
       payload = Value(payload),
       workspaceId = Value(workspaceId);
  static Insertable<Note> custom({
    Expression<String>? job,
    Expression<int>? number,
    Expression<String>? element,
    Expression<String>? payload,
    Expression<String>? workspaceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (job != null) 'job': job,
      if (number != null) 'number': number,
      if (element != null) 'element': element,
      if (payload != null) 'payload': payload,
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotesCompanion copyWith({
    Value<String>? job,
    Value<int>? number,
    Value<String>? element,
    Value<String>? payload,
    Value<String>? workspaceId,
    Value<int>? rowid,
  }) {
    return NotesCompanion(
      job: job ?? this.job,
      number: number ?? this.number,
      element: element ?? this.element,
      payload: payload ?? this.payload,
      workspaceId: workspaceId ?? this.workspaceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (job.present) {
      map['job'] = Variable<String>(job.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (element.present) {
      map['element'] = Variable<String>(element.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotesCompanion(')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ContextEventsTable extends ContextEvents
    with TableInfo<$ContextEventsTable, ContextEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContextEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _staffMeta = const VerificationMeta('staff');
  @override
  late final GeneratedColumn<int> staff = GeneratedColumn<int>(
    'staff',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _barMeta = const VerificationMeta('bar');
  @override
  late final GeneratedColumn<int> bar = GeneratedColumn<int>(
    'bar',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jobMeta = const VerificationMeta('job');
  @override
  late final GeneratedColumn<String> job = GeneratedColumn<String>(
    'job',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elementMeta = const VerificationMeta(
    'element',
  );
  @override
  late final GeneratedColumn<String> element = GeneratedColumn<String>(
    'element',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    workspaceId,
    staff,
    bar,
    revision,
    job,
    number,
    element,
    payload,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'context_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContextEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('staff')) {
      context.handle(
        _staffMeta,
        staff.isAcceptableOrUnknown(data['staff']!, _staffMeta),
      );
    }
    if (data.containsKey('bar')) {
      context.handle(
        _barMeta,
        bar.isAcceptableOrUnknown(data['bar']!, _barMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('job')) {
      context.handle(
        _jobMeta,
        job.isAcceptableOrUnknown(data['job']!, _jobMeta),
      );
    } else if (isInserting) {
      context.missing(_jobMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('element')) {
      context.handle(
        _elementMeta,
        element.isAcceptableOrUnknown(data['element']!, _elementMeta),
      );
    } else if (isInserting) {
      context.missing(_elementMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, job, number, element};
  @override
  ContextEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContextEvent(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      staff: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}staff'],
      ),
      bar: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bar'],
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      job: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      element: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}element'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $ContextEventsTable createAlias(String alias) {
    return $ContextEventsTable(attachedDatabase, alias);
  }
}

class ContextEvent extends DataClass implements Insertable<ContextEvent> {
  final String workspaceId;
  final int? staff;
  final int? bar;
  final int revision;
  final String job;
  final int number;
  final String element;
  final String payload;
  const ContextEvent({
    required this.workspaceId,
    this.staff,
    this.bar,
    required this.revision,
    required this.job,
    required this.number,
    required this.element,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    if (!nullToAbsent || staff != null) {
      map['staff'] = Variable<int>(staff);
    }
    if (!nullToAbsent || bar != null) {
      map['bar'] = Variable<int>(bar);
    }
    map['revision'] = Variable<int>(revision);
    map['job'] = Variable<String>(job);
    map['number'] = Variable<int>(number);
    map['element'] = Variable<String>(element);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  ContextEventsCompanion toCompanion(bool nullToAbsent) {
    return ContextEventsCompanion(
      workspaceId: Value(workspaceId),
      staff: staff == null && nullToAbsent
          ? const Value.absent()
          : Value(staff),
      bar: bar == null && nullToAbsent ? const Value.absent() : Value(bar),
      revision: Value(revision),
      job: Value(job),
      number: Value(number),
      element: Value(element),
      payload: Value(payload),
    );
  }

  factory ContextEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContextEvent(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      staff: serializer.fromJson<int?>(json['staff']),
      bar: serializer.fromJson<int?>(json['bar']),
      revision: serializer.fromJson<int>(json['revision']),
      job: serializer.fromJson<String>(json['job']),
      number: serializer.fromJson<int>(json['number']),
      element: serializer.fromJson<String>(json['element']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'staff': serializer.toJson<int?>(staff),
      'bar': serializer.toJson<int?>(bar),
      'revision': serializer.toJson<int>(revision),
      'job': serializer.toJson<String>(job),
      'number': serializer.toJson<int>(number),
      'element': serializer.toJson<String>(element),
      'payload': serializer.toJson<String>(payload),
    };
  }

  ContextEvent copyWith({
    String? workspaceId,
    Value<int?> staff = const Value.absent(),
    Value<int?> bar = const Value.absent(),
    int? revision,
    String? job,
    int? number,
    String? element,
    String? payload,
  }) => ContextEvent(
    workspaceId: workspaceId ?? this.workspaceId,
    staff: staff.present ? staff.value : this.staff,
    bar: bar.present ? bar.value : this.bar,
    revision: revision ?? this.revision,
    job: job ?? this.job,
    number: number ?? this.number,
    element: element ?? this.element,
    payload: payload ?? this.payload,
  );
  ContextEvent copyWithCompanion(ContextEventsCompanion data) {
    return ContextEvent(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      staff: data.staff.present ? data.staff.value : this.staff,
      bar: data.bar.present ? data.bar.value : this.bar,
      revision: data.revision.present ? data.revision.value : this.revision,
      job: data.job.present ? data.job.value : this.job,
      number: data.number.present ? data.number.value : this.number,
      element: data.element.present ? data.element.value : this.element,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContextEvent(')
          ..write('workspaceId: $workspaceId, ')
          ..write('staff: $staff, ')
          ..write('bar: $bar, ')
          ..write('revision: $revision, ')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    workspaceId,
    staff,
    bar,
    revision,
    job,
    number,
    element,
    payload,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContextEvent &&
          other.workspaceId == this.workspaceId &&
          other.staff == this.staff &&
          other.bar == this.bar &&
          other.revision == this.revision &&
          other.job == this.job &&
          other.number == this.number &&
          other.element == this.element &&
          other.payload == this.payload);
}

class ContextEventsCompanion extends UpdateCompanion<ContextEvent> {
  final Value<String> workspaceId;
  final Value<int?> staff;
  final Value<int?> bar;
  final Value<int> revision;
  final Value<String> job;
  final Value<int> number;
  final Value<String> element;
  final Value<String> payload;
  final Value<int> rowid;
  const ContextEventsCompanion({
    this.workspaceId = const Value.absent(),
    this.staff = const Value.absent(),
    this.bar = const Value.absent(),
    this.revision = const Value.absent(),
    this.job = const Value.absent(),
    this.number = const Value.absent(),
    this.element = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContextEventsCompanion.insert({
    required String workspaceId,
    this.staff = const Value.absent(),
    this.bar = const Value.absent(),
    required int revision,
    required String job,
    required int number,
    required String element,
    required String payload,
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       revision = Value(revision),
       job = Value(job),
       number = Value(number),
       element = Value(element),
       payload = Value(payload);
  static Insertable<ContextEvent> custom({
    Expression<String>? workspaceId,
    Expression<int>? staff,
    Expression<int>? bar,
    Expression<int>? revision,
    Expression<String>? job,
    Expression<int>? number,
    Expression<String>? element,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (staff != null) 'staff': staff,
      if (bar != null) 'bar': bar,
      if (revision != null) 'revision': revision,
      if (job != null) 'job': job,
      if (number != null) 'number': number,
      if (element != null) 'element': element,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContextEventsCompanion copyWith({
    Value<String>? workspaceId,
    Value<int?>? staff,
    Value<int?>? bar,
    Value<int>? revision,
    Value<String>? job,
    Value<int>? number,
    Value<String>? element,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return ContextEventsCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      staff: staff ?? this.staff,
      bar: bar ?? this.bar,
      revision: revision ?? this.revision,
      job: job ?? this.job,
      number: number ?? this.number,
      element: element ?? this.element,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (staff.present) {
      map['staff'] = Variable<int>(staff.value);
    }
    if (bar.present) {
      map['bar'] = Variable<int>(bar.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (job.present) {
      map['job'] = Variable<String>(job.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (element.present) {
      map['element'] = Variable<String>(element.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContextEventsCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('staff: $staff, ')
          ..write('bar: $bar, ')
          ..write('revision: $revision, ')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CorrectionsTable extends Corrections
    with TableInfo<$CorrectionsTable, Correction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CorrectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _staffMeta = const VerificationMeta('staff');
  @override
  late final GeneratedColumn<int> staff = GeneratedColumn<int>(
    'staff',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _barMeta = const VerificationMeta('bar');
  @override
  late final GeneratedColumn<int> bar = GeneratedColumn<int>(
    'bar',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jobMeta = const VerificationMeta('job');
  @override
  late final GeneratedColumn<String> job = GeneratedColumn<String>(
    'job',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elementMeta = const VerificationMeta(
    'element',
  );
  @override
  late final GeneratedColumn<String> element = GeneratedColumn<String>(
    'element',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    workspaceId,
    staff,
    bar,
    revision,
    job,
    number,
    element,
    payload,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'corrections';
  @override
  VerificationContext validateIntegrity(
    Insertable<Correction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('staff')) {
      context.handle(
        _staffMeta,
        staff.isAcceptableOrUnknown(data['staff']!, _staffMeta),
      );
    }
    if (data.containsKey('bar')) {
      context.handle(
        _barMeta,
        bar.isAcceptableOrUnknown(data['bar']!, _barMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('job')) {
      context.handle(
        _jobMeta,
        job.isAcceptableOrUnknown(data['job']!, _jobMeta),
      );
    } else if (isInserting) {
      context.missing(_jobMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('element')) {
      context.handle(
        _elementMeta,
        element.isAcceptableOrUnknown(data['element']!, _elementMeta),
      );
    } else if (isInserting) {
      context.missing(_elementMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, job, number, element};
  @override
  Correction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Correction(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      staff: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}staff'],
      ),
      bar: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bar'],
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      job: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      element: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}element'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $CorrectionsTable createAlias(String alias) {
    return $CorrectionsTable(attachedDatabase, alias);
  }
}

class Correction extends DataClass implements Insertable<Correction> {
  final String workspaceId;
  final int? staff;
  final int? bar;
  final int revision;
  final String job;
  final int number;
  final String element;
  final String payload;
  const Correction({
    required this.workspaceId,
    this.staff,
    this.bar,
    required this.revision,
    required this.job,
    required this.number,
    required this.element,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    if (!nullToAbsent || staff != null) {
      map['staff'] = Variable<int>(staff);
    }
    if (!nullToAbsent || bar != null) {
      map['bar'] = Variable<int>(bar);
    }
    map['revision'] = Variable<int>(revision);
    map['job'] = Variable<String>(job);
    map['number'] = Variable<int>(number);
    map['element'] = Variable<String>(element);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  CorrectionsCompanion toCompanion(bool nullToAbsent) {
    return CorrectionsCompanion(
      workspaceId: Value(workspaceId),
      staff: staff == null && nullToAbsent
          ? const Value.absent()
          : Value(staff),
      bar: bar == null && nullToAbsent ? const Value.absent() : Value(bar),
      revision: Value(revision),
      job: Value(job),
      number: Value(number),
      element: Value(element),
      payload: Value(payload),
    );
  }

  factory Correction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Correction(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      staff: serializer.fromJson<int?>(json['staff']),
      bar: serializer.fromJson<int?>(json['bar']),
      revision: serializer.fromJson<int>(json['revision']),
      job: serializer.fromJson<String>(json['job']),
      number: serializer.fromJson<int>(json['number']),
      element: serializer.fromJson<String>(json['element']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'staff': serializer.toJson<int?>(staff),
      'bar': serializer.toJson<int?>(bar),
      'revision': serializer.toJson<int>(revision),
      'job': serializer.toJson<String>(job),
      'number': serializer.toJson<int>(number),
      'element': serializer.toJson<String>(element),
      'payload': serializer.toJson<String>(payload),
    };
  }

  Correction copyWith({
    String? workspaceId,
    Value<int?> staff = const Value.absent(),
    Value<int?> bar = const Value.absent(),
    int? revision,
    String? job,
    int? number,
    String? element,
    String? payload,
  }) => Correction(
    workspaceId: workspaceId ?? this.workspaceId,
    staff: staff.present ? staff.value : this.staff,
    bar: bar.present ? bar.value : this.bar,
    revision: revision ?? this.revision,
    job: job ?? this.job,
    number: number ?? this.number,
    element: element ?? this.element,
    payload: payload ?? this.payload,
  );
  Correction copyWithCompanion(CorrectionsCompanion data) {
    return Correction(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      staff: data.staff.present ? data.staff.value : this.staff,
      bar: data.bar.present ? data.bar.value : this.bar,
      revision: data.revision.present ? data.revision.value : this.revision,
      job: data.job.present ? data.job.value : this.job,
      number: data.number.present ? data.number.value : this.number,
      element: data.element.present ? data.element.value : this.element,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Correction(')
          ..write('workspaceId: $workspaceId, ')
          ..write('staff: $staff, ')
          ..write('bar: $bar, ')
          ..write('revision: $revision, ')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    workspaceId,
    staff,
    bar,
    revision,
    job,
    number,
    element,
    payload,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Correction &&
          other.workspaceId == this.workspaceId &&
          other.staff == this.staff &&
          other.bar == this.bar &&
          other.revision == this.revision &&
          other.job == this.job &&
          other.number == this.number &&
          other.element == this.element &&
          other.payload == this.payload);
}

class CorrectionsCompanion extends UpdateCompanion<Correction> {
  final Value<String> workspaceId;
  final Value<int?> staff;
  final Value<int?> bar;
  final Value<int> revision;
  final Value<String> job;
  final Value<int> number;
  final Value<String> element;
  final Value<String> payload;
  final Value<int> rowid;
  const CorrectionsCompanion({
    this.workspaceId = const Value.absent(),
    this.staff = const Value.absent(),
    this.bar = const Value.absent(),
    this.revision = const Value.absent(),
    this.job = const Value.absent(),
    this.number = const Value.absent(),
    this.element = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CorrectionsCompanion.insert({
    required String workspaceId,
    this.staff = const Value.absent(),
    this.bar = const Value.absent(),
    required int revision,
    required String job,
    required int number,
    required String element,
    required String payload,
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       revision = Value(revision),
       job = Value(job),
       number = Value(number),
       element = Value(element),
       payload = Value(payload);
  static Insertable<Correction> custom({
    Expression<String>? workspaceId,
    Expression<int>? staff,
    Expression<int>? bar,
    Expression<int>? revision,
    Expression<String>? job,
    Expression<int>? number,
    Expression<String>? element,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (staff != null) 'staff': staff,
      if (bar != null) 'bar': bar,
      if (revision != null) 'revision': revision,
      if (job != null) 'job': job,
      if (number != null) 'number': number,
      if (element != null) 'element': element,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CorrectionsCompanion copyWith({
    Value<String>? workspaceId,
    Value<int?>? staff,
    Value<int?>? bar,
    Value<int>? revision,
    Value<String>? job,
    Value<int>? number,
    Value<String>? element,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return CorrectionsCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      staff: staff ?? this.staff,
      bar: bar ?? this.bar,
      revision: revision ?? this.revision,
      job: job ?? this.job,
      number: number ?? this.number,
      element: element ?? this.element,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (staff.present) {
      map['staff'] = Variable<int>(staff.value);
    }
    if (bar.present) {
      map['bar'] = Variable<int>(bar.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (job.present) {
      map['job'] = Variable<String>(job.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (element.present) {
      map['element'] = Variable<String>(element.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CorrectionsCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('staff: $staff, ')
          ..write('bar: $bar, ')
          ..write('revision: $revision, ')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewIssuesTable extends ReviewIssues
    with TableInfo<$ReviewIssuesTable, ReviewIssue> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewIssuesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _staffMeta = const VerificationMeta('staff');
  @override
  late final GeneratedColumn<int> staff = GeneratedColumn<int>(
    'staff',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _barMeta = const VerificationMeta('bar');
  @override
  late final GeneratedColumn<int> bar = GeneratedColumn<int>(
    'bar',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jobMeta = const VerificationMeta('job');
  @override
  late final GeneratedColumn<String> job = GeneratedColumn<String>(
    'job',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elementMeta = const VerificationMeta(
    'element',
  );
  @override
  late final GeneratedColumn<String> element = GeneratedColumn<String>(
    'element',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    workspaceId,
    staff,
    bar,
    revision,
    job,
    number,
    element,
    payload,
    kind,
    noteId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_issues';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewIssue> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('staff')) {
      context.handle(
        _staffMeta,
        staff.isAcceptableOrUnknown(data['staff']!, _staffMeta),
      );
    }
    if (data.containsKey('bar')) {
      context.handle(
        _barMeta,
        bar.isAcceptableOrUnknown(data['bar']!, _barMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('job')) {
      context.handle(
        _jobMeta,
        job.isAcceptableOrUnknown(data['job']!, _jobMeta),
      );
    } else if (isInserting) {
      context.missing(_jobMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('element')) {
      context.handle(
        _elementMeta,
        element.isAcceptableOrUnknown(data['element']!, _elementMeta),
      );
    } else if (isInserting) {
      context.missing(_elementMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, job, number, element};
  @override
  ReviewIssue map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewIssue(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      staff: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}staff'],
      ),
      bar: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bar'],
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      job: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      element: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}element'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
    );
  }

  @override
  $ReviewIssuesTable createAlias(String alias) {
    return $ReviewIssuesTable(attachedDatabase, alias);
  }
}

class ReviewIssue extends DataClass implements Insertable<ReviewIssue> {
  final String workspaceId;
  final int? staff;
  final int? bar;
  final int revision;
  final String job;
  final int number;
  final String element;
  final String payload;
  final String kind;
  final String noteId;
  const ReviewIssue({
    required this.workspaceId,
    this.staff,
    this.bar,
    required this.revision,
    required this.job,
    required this.number,
    required this.element,
    required this.payload,
    required this.kind,
    required this.noteId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    if (!nullToAbsent || staff != null) {
      map['staff'] = Variable<int>(staff);
    }
    if (!nullToAbsent || bar != null) {
      map['bar'] = Variable<int>(bar);
    }
    map['revision'] = Variable<int>(revision);
    map['job'] = Variable<String>(job);
    map['number'] = Variable<int>(number);
    map['element'] = Variable<String>(element);
    map['payload'] = Variable<String>(payload);
    map['kind'] = Variable<String>(kind);
    map['note_id'] = Variable<String>(noteId);
    return map;
  }

  ReviewIssuesCompanion toCompanion(bool nullToAbsent) {
    return ReviewIssuesCompanion(
      workspaceId: Value(workspaceId),
      staff: staff == null && nullToAbsent
          ? const Value.absent()
          : Value(staff),
      bar: bar == null && nullToAbsent ? const Value.absent() : Value(bar),
      revision: Value(revision),
      job: Value(job),
      number: Value(number),
      element: Value(element),
      payload: Value(payload),
      kind: Value(kind),
      noteId: Value(noteId),
    );
  }

  factory ReviewIssue.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewIssue(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      staff: serializer.fromJson<int?>(json['staff']),
      bar: serializer.fromJson<int?>(json['bar']),
      revision: serializer.fromJson<int>(json['revision']),
      job: serializer.fromJson<String>(json['job']),
      number: serializer.fromJson<int>(json['number']),
      element: serializer.fromJson<String>(json['element']),
      payload: serializer.fromJson<String>(json['payload']),
      kind: serializer.fromJson<String>(json['kind']),
      noteId: serializer.fromJson<String>(json['noteId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'staff': serializer.toJson<int?>(staff),
      'bar': serializer.toJson<int?>(bar),
      'revision': serializer.toJson<int>(revision),
      'job': serializer.toJson<String>(job),
      'number': serializer.toJson<int>(number),
      'element': serializer.toJson<String>(element),
      'payload': serializer.toJson<String>(payload),
      'kind': serializer.toJson<String>(kind),
      'noteId': serializer.toJson<String>(noteId),
    };
  }

  ReviewIssue copyWith({
    String? workspaceId,
    Value<int?> staff = const Value.absent(),
    Value<int?> bar = const Value.absent(),
    int? revision,
    String? job,
    int? number,
    String? element,
    String? payload,
    String? kind,
    String? noteId,
  }) => ReviewIssue(
    workspaceId: workspaceId ?? this.workspaceId,
    staff: staff.present ? staff.value : this.staff,
    bar: bar.present ? bar.value : this.bar,
    revision: revision ?? this.revision,
    job: job ?? this.job,
    number: number ?? this.number,
    element: element ?? this.element,
    payload: payload ?? this.payload,
    kind: kind ?? this.kind,
    noteId: noteId ?? this.noteId,
  );
  ReviewIssue copyWithCompanion(ReviewIssuesCompanion data) {
    return ReviewIssue(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      staff: data.staff.present ? data.staff.value : this.staff,
      bar: data.bar.present ? data.bar.value : this.bar,
      revision: data.revision.present ? data.revision.value : this.revision,
      job: data.job.present ? data.job.value : this.job,
      number: data.number.present ? data.number.value : this.number,
      element: data.element.present ? data.element.value : this.element,
      payload: data.payload.present ? data.payload.value : this.payload,
      kind: data.kind.present ? data.kind.value : this.kind,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewIssue(')
          ..write('workspaceId: $workspaceId, ')
          ..write('staff: $staff, ')
          ..write('bar: $bar, ')
          ..write('revision: $revision, ')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('kind: $kind, ')
          ..write('noteId: $noteId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    workspaceId,
    staff,
    bar,
    revision,
    job,
    number,
    element,
    payload,
    kind,
    noteId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewIssue &&
          other.workspaceId == this.workspaceId &&
          other.staff == this.staff &&
          other.bar == this.bar &&
          other.revision == this.revision &&
          other.job == this.job &&
          other.number == this.number &&
          other.element == this.element &&
          other.payload == this.payload &&
          other.kind == this.kind &&
          other.noteId == this.noteId);
}

class ReviewIssuesCompanion extends UpdateCompanion<ReviewIssue> {
  final Value<String> workspaceId;
  final Value<int?> staff;
  final Value<int?> bar;
  final Value<int> revision;
  final Value<String> job;
  final Value<int> number;
  final Value<String> element;
  final Value<String> payload;
  final Value<String> kind;
  final Value<String> noteId;
  final Value<int> rowid;
  const ReviewIssuesCompanion({
    this.workspaceId = const Value.absent(),
    this.staff = const Value.absent(),
    this.bar = const Value.absent(),
    this.revision = const Value.absent(),
    this.job = const Value.absent(),
    this.number = const Value.absent(),
    this.element = const Value.absent(),
    this.payload = const Value.absent(),
    this.kind = const Value.absent(),
    this.noteId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewIssuesCompanion.insert({
    required String workspaceId,
    this.staff = const Value.absent(),
    this.bar = const Value.absent(),
    required int revision,
    required String job,
    required int number,
    required String element,
    required String payload,
    required String kind,
    required String noteId,
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       revision = Value(revision),
       job = Value(job),
       number = Value(number),
       element = Value(element),
       payload = Value(payload),
       kind = Value(kind),
       noteId = Value(noteId);
  static Insertable<ReviewIssue> custom({
    Expression<String>? workspaceId,
    Expression<int>? staff,
    Expression<int>? bar,
    Expression<int>? revision,
    Expression<String>? job,
    Expression<int>? number,
    Expression<String>? element,
    Expression<String>? payload,
    Expression<String>? kind,
    Expression<String>? noteId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (staff != null) 'staff': staff,
      if (bar != null) 'bar': bar,
      if (revision != null) 'revision': revision,
      if (job != null) 'job': job,
      if (number != null) 'number': number,
      if (element != null) 'element': element,
      if (payload != null) 'payload': payload,
      if (kind != null) 'kind': kind,
      if (noteId != null) 'note_id': noteId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewIssuesCompanion copyWith({
    Value<String>? workspaceId,
    Value<int?>? staff,
    Value<int?>? bar,
    Value<int>? revision,
    Value<String>? job,
    Value<int>? number,
    Value<String>? element,
    Value<String>? payload,
    Value<String>? kind,
    Value<String>? noteId,
    Value<int>? rowid,
  }) {
    return ReviewIssuesCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      staff: staff ?? this.staff,
      bar: bar ?? this.bar,
      revision: revision ?? this.revision,
      job: job ?? this.job,
      number: number ?? this.number,
      element: element ?? this.element,
      payload: payload ?? this.payload,
      kind: kind ?? this.kind,
      noteId: noteId ?? this.noteId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (staff.present) {
      map['staff'] = Variable<int>(staff.value);
    }
    if (bar.present) {
      map['bar'] = Variable<int>(bar.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (job.present) {
      map['job'] = Variable<String>(job.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (element.present) {
      map['element'] = Variable<String>(element.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewIssuesCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('staff: $staff, ')
          ..write('bar: $bar, ')
          ..write('revision: $revision, ')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('kind: $kind, ')
          ..write('noteId: $noteId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnnotationsTable extends Annotations
    with TableInfo<$AnnotationsTable, AnnotationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnnotationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _staffMeta = const VerificationMeta('staff');
  @override
  late final GeneratedColumn<int> staff = GeneratedColumn<int>(
    'staff',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _barMeta = const VerificationMeta('bar');
  @override
  late final GeneratedColumn<int> bar = GeneratedColumn<int>(
    'bar',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jobMeta = const VerificationMeta('job');
  @override
  late final GeneratedColumn<String> job = GeneratedColumn<String>(
    'job',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elementMeta = const VerificationMeta(
    'element',
  );
  @override
  late final GeneratedColumn<String> element = GeneratedColumn<String>(
    'element',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ordinalMeta = const VerificationMeta(
    'ordinal',
  );
  @override
  late final GeneratedColumn<int> ordinal = GeneratedColumn<int>(
    'ordinal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    workspaceId,
    staff,
    bar,
    revision,
    job,
    number,
    element,
    payload,
    groupId,
    ordinal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'annotations';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnnotationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('staff')) {
      context.handle(
        _staffMeta,
        staff.isAcceptableOrUnknown(data['staff']!, _staffMeta),
      );
    }
    if (data.containsKey('bar')) {
      context.handle(
        _barMeta,
        bar.isAcceptableOrUnknown(data['bar']!, _barMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('job')) {
      context.handle(
        _jobMeta,
        job.isAcceptableOrUnknown(data['job']!, _jobMeta),
      );
    } else if (isInserting) {
      context.missing(_jobMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('element')) {
      context.handle(
        _elementMeta,
        element.isAcceptableOrUnknown(data['element']!, _elementMeta),
      );
    } else if (isInserting) {
      context.missing(_elementMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('ordinal')) {
      context.handle(
        _ordinalMeta,
        ordinal.isAcceptableOrUnknown(data['ordinal']!, _ordinalMeta),
      );
    } else if (isInserting) {
      context.missing(_ordinalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, job, number, element};
  @override
  AnnotationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnnotationRow(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      staff: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}staff'],
      ),
      bar: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bar'],
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      job: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      element: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}element'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      ordinal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordinal'],
      )!,
    );
  }

  @override
  $AnnotationsTable createAlias(String alias) {
    return $AnnotationsTable(attachedDatabase, alias);
  }
}

class AnnotationRow extends DataClass implements Insertable<AnnotationRow> {
  final String workspaceId;
  final int? staff;
  final int? bar;
  final int revision;
  final String job;
  final int number;
  final String element;
  final String payload;
  final String groupId;
  final int ordinal;
  const AnnotationRow({
    required this.workspaceId,
    this.staff,
    this.bar,
    required this.revision,
    required this.job,
    required this.number,
    required this.element,
    required this.payload,
    required this.groupId,
    required this.ordinal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    if (!nullToAbsent || staff != null) {
      map['staff'] = Variable<int>(staff);
    }
    if (!nullToAbsent || bar != null) {
      map['bar'] = Variable<int>(bar);
    }
    map['revision'] = Variable<int>(revision);
    map['job'] = Variable<String>(job);
    map['number'] = Variable<int>(number);
    map['element'] = Variable<String>(element);
    map['payload'] = Variable<String>(payload);
    map['group_id'] = Variable<String>(groupId);
    map['ordinal'] = Variable<int>(ordinal);
    return map;
  }

  AnnotationsCompanion toCompanion(bool nullToAbsent) {
    return AnnotationsCompanion(
      workspaceId: Value(workspaceId),
      staff: staff == null && nullToAbsent
          ? const Value.absent()
          : Value(staff),
      bar: bar == null && nullToAbsent ? const Value.absent() : Value(bar),
      revision: Value(revision),
      job: Value(job),
      number: Value(number),
      element: Value(element),
      payload: Value(payload),
      groupId: Value(groupId),
      ordinal: Value(ordinal),
    );
  }

  factory AnnotationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnnotationRow(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      staff: serializer.fromJson<int?>(json['staff']),
      bar: serializer.fromJson<int?>(json['bar']),
      revision: serializer.fromJson<int>(json['revision']),
      job: serializer.fromJson<String>(json['job']),
      number: serializer.fromJson<int>(json['number']),
      element: serializer.fromJson<String>(json['element']),
      payload: serializer.fromJson<String>(json['payload']),
      groupId: serializer.fromJson<String>(json['groupId']),
      ordinal: serializer.fromJson<int>(json['ordinal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'staff': serializer.toJson<int?>(staff),
      'bar': serializer.toJson<int?>(bar),
      'revision': serializer.toJson<int>(revision),
      'job': serializer.toJson<String>(job),
      'number': serializer.toJson<int>(number),
      'element': serializer.toJson<String>(element),
      'payload': serializer.toJson<String>(payload),
      'groupId': serializer.toJson<String>(groupId),
      'ordinal': serializer.toJson<int>(ordinal),
    };
  }

  AnnotationRow copyWith({
    String? workspaceId,
    Value<int?> staff = const Value.absent(),
    Value<int?> bar = const Value.absent(),
    int? revision,
    String? job,
    int? number,
    String? element,
    String? payload,
    String? groupId,
    int? ordinal,
  }) => AnnotationRow(
    workspaceId: workspaceId ?? this.workspaceId,
    staff: staff.present ? staff.value : this.staff,
    bar: bar.present ? bar.value : this.bar,
    revision: revision ?? this.revision,
    job: job ?? this.job,
    number: number ?? this.number,
    element: element ?? this.element,
    payload: payload ?? this.payload,
    groupId: groupId ?? this.groupId,
    ordinal: ordinal ?? this.ordinal,
  );
  AnnotationRow copyWithCompanion(AnnotationsCompanion data) {
    return AnnotationRow(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      staff: data.staff.present ? data.staff.value : this.staff,
      bar: data.bar.present ? data.bar.value : this.bar,
      revision: data.revision.present ? data.revision.value : this.revision,
      job: data.job.present ? data.job.value : this.job,
      number: data.number.present ? data.number.value : this.number,
      element: data.element.present ? data.element.value : this.element,
      payload: data.payload.present ? data.payload.value : this.payload,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      ordinal: data.ordinal.present ? data.ordinal.value : this.ordinal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnnotationRow(')
          ..write('workspaceId: $workspaceId, ')
          ..write('staff: $staff, ')
          ..write('bar: $bar, ')
          ..write('revision: $revision, ')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('groupId: $groupId, ')
          ..write('ordinal: $ordinal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    workspaceId,
    staff,
    bar,
    revision,
    job,
    number,
    element,
    payload,
    groupId,
    ordinal,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnnotationRow &&
          other.workspaceId == this.workspaceId &&
          other.staff == this.staff &&
          other.bar == this.bar &&
          other.revision == this.revision &&
          other.job == this.job &&
          other.number == this.number &&
          other.element == this.element &&
          other.payload == this.payload &&
          other.groupId == this.groupId &&
          other.ordinal == this.ordinal);
}

class AnnotationsCompanion extends UpdateCompanion<AnnotationRow> {
  final Value<String> workspaceId;
  final Value<int?> staff;
  final Value<int?> bar;
  final Value<int> revision;
  final Value<String> job;
  final Value<int> number;
  final Value<String> element;
  final Value<String> payload;
  final Value<String> groupId;
  final Value<int> ordinal;
  final Value<int> rowid;
  const AnnotationsCompanion({
    this.workspaceId = const Value.absent(),
    this.staff = const Value.absent(),
    this.bar = const Value.absent(),
    this.revision = const Value.absent(),
    this.job = const Value.absent(),
    this.number = const Value.absent(),
    this.element = const Value.absent(),
    this.payload = const Value.absent(),
    this.groupId = const Value.absent(),
    this.ordinal = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnnotationsCompanion.insert({
    required String workspaceId,
    this.staff = const Value.absent(),
    this.bar = const Value.absent(),
    required int revision,
    required String job,
    required int number,
    required String element,
    required String payload,
    required String groupId,
    required int ordinal,
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       revision = Value(revision),
       job = Value(job),
       number = Value(number),
       element = Value(element),
       payload = Value(payload),
       groupId = Value(groupId),
       ordinal = Value(ordinal);
  static Insertable<AnnotationRow> custom({
    Expression<String>? workspaceId,
    Expression<int>? staff,
    Expression<int>? bar,
    Expression<int>? revision,
    Expression<String>? job,
    Expression<int>? number,
    Expression<String>? element,
    Expression<String>? payload,
    Expression<String>? groupId,
    Expression<int>? ordinal,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (staff != null) 'staff': staff,
      if (bar != null) 'bar': bar,
      if (revision != null) 'revision': revision,
      if (job != null) 'job': job,
      if (number != null) 'number': number,
      if (element != null) 'element': element,
      if (payload != null) 'payload': payload,
      if (groupId != null) 'group_id': groupId,
      if (ordinal != null) 'ordinal': ordinal,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnnotationsCompanion copyWith({
    Value<String>? workspaceId,
    Value<int?>? staff,
    Value<int?>? bar,
    Value<int>? revision,
    Value<String>? job,
    Value<int>? number,
    Value<String>? element,
    Value<String>? payload,
    Value<String>? groupId,
    Value<int>? ordinal,
    Value<int>? rowid,
  }) {
    return AnnotationsCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      staff: staff ?? this.staff,
      bar: bar ?? this.bar,
      revision: revision ?? this.revision,
      job: job ?? this.job,
      number: number ?? this.number,
      element: element ?? this.element,
      payload: payload ?? this.payload,
      groupId: groupId ?? this.groupId,
      ordinal: ordinal ?? this.ordinal,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (staff.present) {
      map['staff'] = Variable<int>(staff.value);
    }
    if (bar.present) {
      map['bar'] = Variable<int>(bar.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (job.present) {
      map['job'] = Variable<String>(job.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (element.present) {
      map['element'] = Variable<String>(element.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (ordinal.present) {
      map['ordinal'] = Variable<int>(ordinal.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnnotationsCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('staff: $staff, ')
          ..write('bar: $bar, ')
          ..write('revision: $revision, ')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('groupId: $groupId, ')
          ..write('ordinal: $ordinal, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnnotationGroupsTable extends AnnotationGroups
    with TableInfo<$AnnotationGroupsTable, AnnotationGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnnotationGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _staffMeta = const VerificationMeta('staff');
  @override
  late final GeneratedColumn<int> staff = GeneratedColumn<int>(
    'staff',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _barMeta = const VerificationMeta('bar');
  @override
  late final GeneratedColumn<int> bar = GeneratedColumn<int>(
    'bar',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jobMeta = const VerificationMeta('job');
  @override
  late final GeneratedColumn<String> job = GeneratedColumn<String>(
    'job',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elementMeta = const VerificationMeta(
    'element',
  );
  @override
  late final GeneratedColumn<String> element = GeneratedColumn<String>(
    'element',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    workspaceId,
    staff,
    bar,
    revision,
    job,
    number,
    element,
    payload,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'annotation_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnnotationGroup> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('staff')) {
      context.handle(
        _staffMeta,
        staff.isAcceptableOrUnknown(data['staff']!, _staffMeta),
      );
    }
    if (data.containsKey('bar')) {
      context.handle(
        _barMeta,
        bar.isAcceptableOrUnknown(data['bar']!, _barMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('job')) {
      context.handle(
        _jobMeta,
        job.isAcceptableOrUnknown(data['job']!, _jobMeta),
      );
    } else if (isInserting) {
      context.missing(_jobMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('element')) {
      context.handle(
        _elementMeta,
        element.isAcceptableOrUnknown(data['element']!, _elementMeta),
      );
    } else if (isInserting) {
      context.missing(_elementMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, job, number, element};
  @override
  AnnotationGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnnotationGroup(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      staff: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}staff'],
      ),
      bar: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bar'],
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      job: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      element: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}element'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $AnnotationGroupsTable createAlias(String alias) {
    return $AnnotationGroupsTable(attachedDatabase, alias);
  }
}

class AnnotationGroup extends DataClass implements Insertable<AnnotationGroup> {
  final String workspaceId;
  final int? staff;
  final int? bar;
  final int revision;
  final String job;
  final int number;
  final String element;
  final String payload;
  const AnnotationGroup({
    required this.workspaceId,
    this.staff,
    this.bar,
    required this.revision,
    required this.job,
    required this.number,
    required this.element,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    if (!nullToAbsent || staff != null) {
      map['staff'] = Variable<int>(staff);
    }
    if (!nullToAbsent || bar != null) {
      map['bar'] = Variable<int>(bar);
    }
    map['revision'] = Variable<int>(revision);
    map['job'] = Variable<String>(job);
    map['number'] = Variable<int>(number);
    map['element'] = Variable<String>(element);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  AnnotationGroupsCompanion toCompanion(bool nullToAbsent) {
    return AnnotationGroupsCompanion(
      workspaceId: Value(workspaceId),
      staff: staff == null && nullToAbsent
          ? const Value.absent()
          : Value(staff),
      bar: bar == null && nullToAbsent ? const Value.absent() : Value(bar),
      revision: Value(revision),
      job: Value(job),
      number: Value(number),
      element: Value(element),
      payload: Value(payload),
    );
  }

  factory AnnotationGroup.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnnotationGroup(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      staff: serializer.fromJson<int?>(json['staff']),
      bar: serializer.fromJson<int?>(json['bar']),
      revision: serializer.fromJson<int>(json['revision']),
      job: serializer.fromJson<String>(json['job']),
      number: serializer.fromJson<int>(json['number']),
      element: serializer.fromJson<String>(json['element']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'staff': serializer.toJson<int?>(staff),
      'bar': serializer.toJson<int?>(bar),
      'revision': serializer.toJson<int>(revision),
      'job': serializer.toJson<String>(job),
      'number': serializer.toJson<int>(number),
      'element': serializer.toJson<String>(element),
      'payload': serializer.toJson<String>(payload),
    };
  }

  AnnotationGroup copyWith({
    String? workspaceId,
    Value<int?> staff = const Value.absent(),
    Value<int?> bar = const Value.absent(),
    int? revision,
    String? job,
    int? number,
    String? element,
    String? payload,
  }) => AnnotationGroup(
    workspaceId: workspaceId ?? this.workspaceId,
    staff: staff.present ? staff.value : this.staff,
    bar: bar.present ? bar.value : this.bar,
    revision: revision ?? this.revision,
    job: job ?? this.job,
    number: number ?? this.number,
    element: element ?? this.element,
    payload: payload ?? this.payload,
  );
  AnnotationGroup copyWithCompanion(AnnotationGroupsCompanion data) {
    return AnnotationGroup(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      staff: data.staff.present ? data.staff.value : this.staff,
      bar: data.bar.present ? data.bar.value : this.bar,
      revision: data.revision.present ? data.revision.value : this.revision,
      job: data.job.present ? data.job.value : this.job,
      number: data.number.present ? data.number.value : this.number,
      element: data.element.present ? data.element.value : this.element,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnnotationGroup(')
          ..write('workspaceId: $workspaceId, ')
          ..write('staff: $staff, ')
          ..write('bar: $bar, ')
          ..write('revision: $revision, ')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    workspaceId,
    staff,
    bar,
    revision,
    job,
    number,
    element,
    payload,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnnotationGroup &&
          other.workspaceId == this.workspaceId &&
          other.staff == this.staff &&
          other.bar == this.bar &&
          other.revision == this.revision &&
          other.job == this.job &&
          other.number == this.number &&
          other.element == this.element &&
          other.payload == this.payload);
}

class AnnotationGroupsCompanion extends UpdateCompanion<AnnotationGroup> {
  final Value<String> workspaceId;
  final Value<int?> staff;
  final Value<int?> bar;
  final Value<int> revision;
  final Value<String> job;
  final Value<int> number;
  final Value<String> element;
  final Value<String> payload;
  final Value<int> rowid;
  const AnnotationGroupsCompanion({
    this.workspaceId = const Value.absent(),
    this.staff = const Value.absent(),
    this.bar = const Value.absent(),
    this.revision = const Value.absent(),
    this.job = const Value.absent(),
    this.number = const Value.absent(),
    this.element = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnnotationGroupsCompanion.insert({
    required String workspaceId,
    this.staff = const Value.absent(),
    this.bar = const Value.absent(),
    required int revision,
    required String job,
    required int number,
    required String element,
    required String payload,
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       revision = Value(revision),
       job = Value(job),
       number = Value(number),
       element = Value(element),
       payload = Value(payload);
  static Insertable<AnnotationGroup> custom({
    Expression<String>? workspaceId,
    Expression<int>? staff,
    Expression<int>? bar,
    Expression<int>? revision,
    Expression<String>? job,
    Expression<int>? number,
    Expression<String>? element,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (staff != null) 'staff': staff,
      if (bar != null) 'bar': bar,
      if (revision != null) 'revision': revision,
      if (job != null) 'job': job,
      if (number != null) 'number': number,
      if (element != null) 'element': element,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnnotationGroupsCompanion copyWith({
    Value<String>? workspaceId,
    Value<int?>? staff,
    Value<int?>? bar,
    Value<int>? revision,
    Value<String>? job,
    Value<int>? number,
    Value<String>? element,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return AnnotationGroupsCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      staff: staff ?? this.staff,
      bar: bar ?? this.bar,
      revision: revision ?? this.revision,
      job: job ?? this.job,
      number: number ?? this.number,
      element: element ?? this.element,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (staff.present) {
      map['staff'] = Variable<int>(staff.value);
    }
    if (bar.present) {
      map['bar'] = Variable<int>(bar.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (job.present) {
      map['job'] = Variable<String>(job.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (element.present) {
      map['element'] = Variable<String>(element.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnnotationGroupsCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('staff: $staff, ')
          ..write('bar: $bar, ')
          ..write('revision: $revision, ')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StylesTable extends Styles with TableInfo<$StylesTable, Style> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StylesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _jobMeta = const VerificationMeta('job');
  @override
  late final GeneratedColumn<String> job = GeneratedColumn<String>(
    'job',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elementMeta = const VerificationMeta(
    'element',
  );
  @override
  late final GeneratedColumn<String> element = GeneratedColumn<String>(
    'element',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    job,
    number,
    element,
    payload,
    workspaceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'styles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Style> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('job')) {
      context.handle(
        _jobMeta,
        job.isAcceptableOrUnknown(data['job']!, _jobMeta),
      );
    } else if (isInserting) {
      context.missing(_jobMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('element')) {
      context.handle(
        _elementMeta,
        element.isAcceptableOrUnknown(data['element']!, _elementMeta),
      );
    } else if (isInserting) {
      context.missing(_elementMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, job, number, element};
  @override
  Style map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Style(
      job: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      element: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}element'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
    );
  }

  @override
  $StylesTable createAlias(String alias) {
    return $StylesTable(attachedDatabase, alias);
  }
}

class Style extends DataClass implements Insertable<Style> {
  final String job;
  final int number;
  final String element;
  final String payload;
  final String workspaceId;
  const Style({
    required this.job,
    required this.number,
    required this.element,
    required this.payload,
    required this.workspaceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['job'] = Variable<String>(job);
    map['number'] = Variable<int>(number);
    map['element'] = Variable<String>(element);
    map['payload'] = Variable<String>(payload);
    map['workspace_id'] = Variable<String>(workspaceId);
    return map;
  }

  StylesCompanion toCompanion(bool nullToAbsent) {
    return StylesCompanion(
      job: Value(job),
      number: Value(number),
      element: Value(element),
      payload: Value(payload),
      workspaceId: Value(workspaceId),
    );
  }

  factory Style.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Style(
      job: serializer.fromJson<String>(json['job']),
      number: serializer.fromJson<int>(json['number']),
      element: serializer.fromJson<String>(json['element']),
      payload: serializer.fromJson<String>(json['payload']),
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'job': serializer.toJson<String>(job),
      'number': serializer.toJson<int>(number),
      'element': serializer.toJson<String>(element),
      'payload': serializer.toJson<String>(payload),
      'workspaceId': serializer.toJson<String>(workspaceId),
    };
  }

  Style copyWith({
    String? job,
    int? number,
    String? element,
    String? payload,
    String? workspaceId,
  }) => Style(
    job: job ?? this.job,
    number: number ?? this.number,
    element: element ?? this.element,
    payload: payload ?? this.payload,
    workspaceId: workspaceId ?? this.workspaceId,
  );
  Style copyWithCompanion(StylesCompanion data) {
    return Style(
      job: data.job.present ? data.job.value : this.job,
      number: data.number.present ? data.number.value : this.number,
      element: data.element.present ? data.element.value : this.element,
      payload: data.payload.present ? data.payload.value : this.payload,
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Style(')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('workspaceId: $workspaceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(job, number, element, payload, workspaceId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Style &&
          other.job == this.job &&
          other.number == this.number &&
          other.element == this.element &&
          other.payload == this.payload &&
          other.workspaceId == this.workspaceId);
}

class StylesCompanion extends UpdateCompanion<Style> {
  final Value<String> job;
  final Value<int> number;
  final Value<String> element;
  final Value<String> payload;
  final Value<String> workspaceId;
  final Value<int> rowid;
  const StylesCompanion({
    this.job = const Value.absent(),
    this.number = const Value.absent(),
    this.element = const Value.absent(),
    this.payload = const Value.absent(),
    this.workspaceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StylesCompanion.insert({
    required String job,
    required int number,
    required String element,
    required String payload,
    required String workspaceId,
    this.rowid = const Value.absent(),
  }) : job = Value(job),
       number = Value(number),
       element = Value(element),
       payload = Value(payload),
       workspaceId = Value(workspaceId);
  static Insertable<Style> custom({
    Expression<String>? job,
    Expression<int>? number,
    Expression<String>? element,
    Expression<String>? payload,
    Expression<String>? workspaceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (job != null) 'job': job,
      if (number != null) 'number': number,
      if (element != null) 'element': element,
      if (payload != null) 'payload': payload,
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StylesCompanion copyWith({
    Value<String>? job,
    Value<int>? number,
    Value<String>? element,
    Value<String>? payload,
    Value<String>? workspaceId,
    Value<int>? rowid,
  }) {
    return StylesCompanion(
      job: job ?? this.job,
      number: number ?? this.number,
      element: element ?? this.element,
      payload: payload ?? this.payload,
      workspaceId: workspaceId ?? this.workspaceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (job.present) {
      map['job'] = Variable<String>(job.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (element.present) {
      map['element'] = Variable<String>(element.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StylesCompanion(')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProjectSettingsTable extends ProjectSettings
    with TableInfo<$ProjectSettingsTable, ProjectSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _paletteMeta = const VerificationMeta(
    'palette',
  );
  @override
  late final GeneratedColumn<String> palette = GeneratedColumn<String>(
    'palette',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [workspaceId, palette];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'project_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProjectSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('palette')) {
      context.handle(
        _paletteMeta,
        palette.isAcceptableOrUnknown(data['palette']!, _paletteMeta),
      );
    } else if (isInserting) {
      context.missing(_paletteMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId};
  @override
  ProjectSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProjectSetting(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      palette: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}palette'],
      )!,
    );
  }

  @override
  $ProjectSettingsTable createAlias(String alias) {
    return $ProjectSettingsTable(attachedDatabase, alias);
  }
}

class ProjectSetting extends DataClass implements Insertable<ProjectSetting> {
  final String workspaceId;
  final String palette;
  const ProjectSetting({required this.workspaceId, required this.palette});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    map['palette'] = Variable<String>(palette);
    return map;
  }

  ProjectSettingsCompanion toCompanion(bool nullToAbsent) {
    return ProjectSettingsCompanion(
      workspaceId: Value(workspaceId),
      palette: Value(palette),
    );
  }

  factory ProjectSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProjectSetting(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      palette: serializer.fromJson<String>(json['palette']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'palette': serializer.toJson<String>(palette),
    };
  }

  ProjectSetting copyWith({String? workspaceId, String? palette}) =>
      ProjectSetting(
        workspaceId: workspaceId ?? this.workspaceId,
        palette: palette ?? this.palette,
      );
  ProjectSetting copyWithCompanion(ProjectSettingsCompanion data) {
    return ProjectSetting(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      palette: data.palette.present ? data.palette.value : this.palette,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProjectSetting(')
          ..write('workspaceId: $workspaceId, ')
          ..write('palette: $palette')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(workspaceId, palette);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProjectSetting &&
          other.workspaceId == this.workspaceId &&
          other.palette == this.palette);
}

class ProjectSettingsCompanion extends UpdateCompanion<ProjectSetting> {
  final Value<String> workspaceId;
  final Value<String> palette;
  final Value<int> rowid;
  const ProjectSettingsCompanion({
    this.workspaceId = const Value.absent(),
    this.palette = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProjectSettingsCompanion.insert({
    required String workspaceId,
    required String palette,
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       palette = Value(palette);
  static Insertable<ProjectSetting> custom({
    Expression<String>? workspaceId,
    Expression<String>? palette,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (palette != null) 'palette': palette,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProjectSettingsCompanion copyWith({
    Value<String>? workspaceId,
    Value<String>? palette,
    Value<int>? rowid,
  }) {
    return ProjectSettingsCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      palette: palette ?? this.palette,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (palette.present) {
      map['palette'] = Variable<String>(palette.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectSettingsCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('palette: $palette, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PageMasksTable extends PageMasks
    with TableInfo<$PageMasksTable, PageMask> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PageMasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _jobMeta = const VerificationMeta('job');
  @override
  late final GeneratedColumn<String> job = GeneratedColumn<String>(
    'job',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pixelsWideMeta = const VerificationMeta(
    'pixelsWide',
  );
  @override
  late final GeneratedColumn<int> pixelsWide = GeneratedColumn<int>(
    'pixels_wide',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pixelsHighMeta = const VerificationMeta(
    'pixelsHigh',
  );
  @override
  late final GeneratedColumn<int> pixelsHigh = GeneratedColumn<int>(
    'pixels_high',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sxMeta = const VerificationMeta('sx');
  @override
  late final GeneratedColumn<double> sx = GeneratedColumn<double>(
    'sx',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syMeta = const VerificationMeta('sy');
  @override
  late final GeneratedColumn<double> sy = GeneratedColumn<double>(
    'sy',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _compressedMeta = const VerificationMeta(
    'compressed',
  );
  @override
  late final GeneratedColumn<Uint8List> compressed = GeneratedColumn<Uint8List>(
    'compressed',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    workspaceId,
    job,
    number,
    pixelsWide,
    pixelsHigh,
    sx,
    sy,
    compressed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'page_masks';
  @override
  VerificationContext validateIntegrity(
    Insertable<PageMask> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('job')) {
      context.handle(
        _jobMeta,
        job.isAcceptableOrUnknown(data['job']!, _jobMeta),
      );
    } else if (isInserting) {
      context.missing(_jobMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('pixels_wide')) {
      context.handle(
        _pixelsWideMeta,
        pixelsWide.isAcceptableOrUnknown(data['pixels_wide']!, _pixelsWideMeta),
      );
    } else if (isInserting) {
      context.missing(_pixelsWideMeta);
    }
    if (data.containsKey('pixels_high')) {
      context.handle(
        _pixelsHighMeta,
        pixelsHigh.isAcceptableOrUnknown(data['pixels_high']!, _pixelsHighMeta),
      );
    } else if (isInserting) {
      context.missing(_pixelsHighMeta);
    }
    if (data.containsKey('sx')) {
      context.handle(_sxMeta, sx.isAcceptableOrUnknown(data['sx']!, _sxMeta));
    } else if (isInserting) {
      context.missing(_sxMeta);
    }
    if (data.containsKey('sy')) {
      context.handle(_syMeta, sy.isAcceptableOrUnknown(data['sy']!, _syMeta));
    } else if (isInserting) {
      context.missing(_syMeta);
    }
    if (data.containsKey('compressed')) {
      context.handle(
        _compressedMeta,
        compressed.isAcceptableOrUnknown(data['compressed']!, _compressedMeta),
      );
    } else if (isInserting) {
      context.missing(_compressedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, job, number};
  @override
  PageMask map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PageMask(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      job: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      pixelsWide: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pixels_wide'],
      )!,
      pixelsHigh: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pixels_high'],
      )!,
      sx: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sx'],
      )!,
      sy: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sy'],
      )!,
      compressed: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}compressed'],
      )!,
    );
  }

  @override
  $PageMasksTable createAlias(String alias) {
    return $PageMasksTable(attachedDatabase, alias);
  }
}

class PageMask extends DataClass implements Insertable<PageMask> {
  final String workspaceId;
  final String job;
  final int number;
  final int pixelsWide;
  final int pixelsHigh;
  final double sx;
  final double sy;
  final Uint8List compressed;
  const PageMask({
    required this.workspaceId,
    required this.job,
    required this.number,
    required this.pixelsWide,
    required this.pixelsHigh,
    required this.sx,
    required this.sy,
    required this.compressed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    map['job'] = Variable<String>(job);
    map['number'] = Variable<int>(number);
    map['pixels_wide'] = Variable<int>(pixelsWide);
    map['pixels_high'] = Variable<int>(pixelsHigh);
    map['sx'] = Variable<double>(sx);
    map['sy'] = Variable<double>(sy);
    map['compressed'] = Variable<Uint8List>(compressed);
    return map;
  }

  PageMasksCompanion toCompanion(bool nullToAbsent) {
    return PageMasksCompanion(
      workspaceId: Value(workspaceId),
      job: Value(job),
      number: Value(number),
      pixelsWide: Value(pixelsWide),
      pixelsHigh: Value(pixelsHigh),
      sx: Value(sx),
      sy: Value(sy),
      compressed: Value(compressed),
    );
  }

  factory PageMask.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PageMask(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      job: serializer.fromJson<String>(json['job']),
      number: serializer.fromJson<int>(json['number']),
      pixelsWide: serializer.fromJson<int>(json['pixelsWide']),
      pixelsHigh: serializer.fromJson<int>(json['pixelsHigh']),
      sx: serializer.fromJson<double>(json['sx']),
      sy: serializer.fromJson<double>(json['sy']),
      compressed: serializer.fromJson<Uint8List>(json['compressed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'job': serializer.toJson<String>(job),
      'number': serializer.toJson<int>(number),
      'pixelsWide': serializer.toJson<int>(pixelsWide),
      'pixelsHigh': serializer.toJson<int>(pixelsHigh),
      'sx': serializer.toJson<double>(sx),
      'sy': serializer.toJson<double>(sy),
      'compressed': serializer.toJson<Uint8List>(compressed),
    };
  }

  PageMask copyWith({
    String? workspaceId,
    String? job,
    int? number,
    int? pixelsWide,
    int? pixelsHigh,
    double? sx,
    double? sy,
    Uint8List? compressed,
  }) => PageMask(
    workspaceId: workspaceId ?? this.workspaceId,
    job: job ?? this.job,
    number: number ?? this.number,
    pixelsWide: pixelsWide ?? this.pixelsWide,
    pixelsHigh: pixelsHigh ?? this.pixelsHigh,
    sx: sx ?? this.sx,
    sy: sy ?? this.sy,
    compressed: compressed ?? this.compressed,
  );
  PageMask copyWithCompanion(PageMasksCompanion data) {
    return PageMask(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      job: data.job.present ? data.job.value : this.job,
      number: data.number.present ? data.number.value : this.number,
      pixelsWide: data.pixelsWide.present
          ? data.pixelsWide.value
          : this.pixelsWide,
      pixelsHigh: data.pixelsHigh.present
          ? data.pixelsHigh.value
          : this.pixelsHigh,
      sx: data.sx.present ? data.sx.value : this.sx,
      sy: data.sy.present ? data.sy.value : this.sy,
      compressed: data.compressed.present
          ? data.compressed.value
          : this.compressed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PageMask(')
          ..write('workspaceId: $workspaceId, ')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('pixelsWide: $pixelsWide, ')
          ..write('pixelsHigh: $pixelsHigh, ')
          ..write('sx: $sx, ')
          ..write('sy: $sy, ')
          ..write('compressed: $compressed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    workspaceId,
    job,
    number,
    pixelsWide,
    pixelsHigh,
    sx,
    sy,
    $driftBlobEquality.hash(compressed),
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PageMask &&
          other.workspaceId == this.workspaceId &&
          other.job == this.job &&
          other.number == this.number &&
          other.pixelsWide == this.pixelsWide &&
          other.pixelsHigh == this.pixelsHigh &&
          other.sx == this.sx &&
          other.sy == this.sy &&
          $driftBlobEquality.equals(other.compressed, this.compressed));
}

class PageMasksCompanion extends UpdateCompanion<PageMask> {
  final Value<String> workspaceId;
  final Value<String> job;
  final Value<int> number;
  final Value<int> pixelsWide;
  final Value<int> pixelsHigh;
  final Value<double> sx;
  final Value<double> sy;
  final Value<Uint8List> compressed;
  final Value<int> rowid;
  const PageMasksCompanion({
    this.workspaceId = const Value.absent(),
    this.job = const Value.absent(),
    this.number = const Value.absent(),
    this.pixelsWide = const Value.absent(),
    this.pixelsHigh = const Value.absent(),
    this.sx = const Value.absent(),
    this.sy = const Value.absent(),
    this.compressed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PageMasksCompanion.insert({
    required String workspaceId,
    required String job,
    required int number,
    required int pixelsWide,
    required int pixelsHigh,
    required double sx,
    required double sy,
    required Uint8List compressed,
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       job = Value(job),
       number = Value(number),
       pixelsWide = Value(pixelsWide),
       pixelsHigh = Value(pixelsHigh),
       sx = Value(sx),
       sy = Value(sy),
       compressed = Value(compressed);
  static Insertable<PageMask> custom({
    Expression<String>? workspaceId,
    Expression<String>? job,
    Expression<int>? number,
    Expression<int>? pixelsWide,
    Expression<int>? pixelsHigh,
    Expression<double>? sx,
    Expression<double>? sy,
    Expression<Uint8List>? compressed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (job != null) 'job': job,
      if (number != null) 'number': number,
      if (pixelsWide != null) 'pixels_wide': pixelsWide,
      if (pixelsHigh != null) 'pixels_high': pixelsHigh,
      if (sx != null) 'sx': sx,
      if (sy != null) 'sy': sy,
      if (compressed != null) 'compressed': compressed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PageMasksCompanion copyWith({
    Value<String>? workspaceId,
    Value<String>? job,
    Value<int>? number,
    Value<int>? pixelsWide,
    Value<int>? pixelsHigh,
    Value<double>? sx,
    Value<double>? sy,
    Value<Uint8List>? compressed,
    Value<int>? rowid,
  }) {
    return PageMasksCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      job: job ?? this.job,
      number: number ?? this.number,
      pixelsWide: pixelsWide ?? this.pixelsWide,
      pixelsHigh: pixelsHigh ?? this.pixelsHigh,
      sx: sx ?? this.sx,
      sy: sy ?? this.sy,
      compressed: compressed ?? this.compressed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (job.present) {
      map['job'] = Variable<String>(job.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (pixelsWide.present) {
      map['pixels_wide'] = Variable<int>(pixelsWide.value);
    }
    if (pixelsHigh.present) {
      map['pixels_high'] = Variable<int>(pixelsHigh.value);
    }
    if (sx.present) {
      map['sx'] = Variable<double>(sx.value);
    }
    if (sy.present) {
      map['sy'] = Variable<double>(sy.value);
    }
    if (compressed.present) {
      map['compressed'] = Variable<Uint8List>(compressed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PageMasksCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('job: $job, ')
          ..write('number: $number, ')
          ..write('pixelsWide: $pixelsWide, ')
          ..write('pixelsHigh: $pixelsHigh, ')
          ..write('sx: $sx, ')
          ..write('sy: $sy, ')
          ..write('compressed: $compressed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EditLayersTable extends EditLayers
    with TableInfo<$EditLayersTable, EditLayer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EditLayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elementMeta = const VerificationMeta(
    'element',
  );
  @override
  late final GeneratedColumn<String> element = GeneratedColumn<String>(
    'element',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [workspaceId, number, element, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'edit_layers';
  @override
  VerificationContext validateIntegrity(
    Insertable<EditLayer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('element')) {
      context.handle(
        _elementMeta,
        element.isAcceptableOrUnknown(data['element']!, _elementMeta),
      );
    } else if (isInserting) {
      context.missing(_elementMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, number, element};
  @override
  EditLayer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EditLayer(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      element: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}element'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $EditLayersTable createAlias(String alias) {
    return $EditLayersTable(attachedDatabase, alias);
  }
}

class EditLayer extends DataClass implements Insertable<EditLayer> {
  final String workspaceId;
  final int number;
  final String element;
  final String payload;
  const EditLayer({
    required this.workspaceId,
    required this.number,
    required this.element,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    map['number'] = Variable<int>(number);
    map['element'] = Variable<String>(element);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  EditLayersCompanion toCompanion(bool nullToAbsent) {
    return EditLayersCompanion(
      workspaceId: Value(workspaceId),
      number: Value(number),
      element: Value(element),
      payload: Value(payload),
    );
  }

  factory EditLayer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EditLayer(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      number: serializer.fromJson<int>(json['number']),
      element: serializer.fromJson<String>(json['element']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'number': serializer.toJson<int>(number),
      'element': serializer.toJson<String>(element),
      'payload': serializer.toJson<String>(payload),
    };
  }

  EditLayer copyWith({
    String? workspaceId,
    int? number,
    String? element,
    String? payload,
  }) => EditLayer(
    workspaceId: workspaceId ?? this.workspaceId,
    number: number ?? this.number,
    element: element ?? this.element,
    payload: payload ?? this.payload,
  );
  EditLayer copyWithCompanion(EditLayersCompanion data) {
    return EditLayer(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      number: data.number.present ? data.number.value : this.number,
      element: data.element.present ? data.element.value : this.element,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EditLayer(')
          ..write('workspaceId: $workspaceId, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(workspaceId, number, element, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EditLayer &&
          other.workspaceId == this.workspaceId &&
          other.number == this.number &&
          other.element == this.element &&
          other.payload == this.payload);
}

class EditLayersCompanion extends UpdateCompanion<EditLayer> {
  final Value<String> workspaceId;
  final Value<int> number;
  final Value<String> element;
  final Value<String> payload;
  final Value<int> rowid;
  const EditLayersCompanion({
    this.workspaceId = const Value.absent(),
    this.number = const Value.absent(),
    this.element = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EditLayersCompanion.insert({
    required String workspaceId,
    required int number,
    required String element,
    required String payload,
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       number = Value(number),
       element = Value(element),
       payload = Value(payload);
  static Insertable<EditLayer> custom({
    Expression<String>? workspaceId,
    Expression<int>? number,
    Expression<String>? element,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (number != null) 'number': number,
      if (element != null) 'element': element,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EditLayersCompanion copyWith({
    Value<String>? workspaceId,
    Value<int>? number,
    Value<String>? element,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return EditLayersCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      number: number ?? this.number,
      element: element ?? this.element,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (element.present) {
      map['element'] = Variable<String>(element.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EditLayersCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingEditsTable extends PendingEdits
    with TableInfo<$PendingEditsTable, PendingEdit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingEditsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elementMeta = const VerificationMeta(
    'element',
  );
  @override
  late final GeneratedColumn<String> element = GeneratedColumn<String>(
    'element',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [number, element, payload, workspaceId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_edits';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingEdit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('element')) {
      context.handle(
        _elementMeta,
        element.isAcceptableOrUnknown(data['element']!, _elementMeta),
      );
    } else if (isInserting) {
      context.missing(_elementMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, number, element};
  @override
  PendingEdit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingEdit(
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      element: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}element'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
    );
  }

  @override
  $PendingEditsTable createAlias(String alias) {
    return $PendingEditsTable(attachedDatabase, alias);
  }
}

class PendingEdit extends DataClass implements Insertable<PendingEdit> {
  final int number;
  final String element;
  final String payload;
  final String workspaceId;
  const PendingEdit({
    required this.number,
    required this.element,
    required this.payload,
    required this.workspaceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['number'] = Variable<int>(number);
    map['element'] = Variable<String>(element);
    map['payload'] = Variable<String>(payload);
    map['workspace_id'] = Variable<String>(workspaceId);
    return map;
  }

  PendingEditsCompanion toCompanion(bool nullToAbsent) {
    return PendingEditsCompanion(
      number: Value(number),
      element: Value(element),
      payload: Value(payload),
      workspaceId: Value(workspaceId),
    );
  }

  factory PendingEdit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingEdit(
      number: serializer.fromJson<int>(json['number']),
      element: serializer.fromJson<String>(json['element']),
      payload: serializer.fromJson<String>(json['payload']),
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'number': serializer.toJson<int>(number),
      'element': serializer.toJson<String>(element),
      'payload': serializer.toJson<String>(payload),
      'workspaceId': serializer.toJson<String>(workspaceId),
    };
  }

  PendingEdit copyWith({
    int? number,
    String? element,
    String? payload,
    String? workspaceId,
  }) => PendingEdit(
    number: number ?? this.number,
    element: element ?? this.element,
    payload: payload ?? this.payload,
    workspaceId: workspaceId ?? this.workspaceId,
  );
  PendingEdit copyWithCompanion(PendingEditsCompanion data) {
    return PendingEdit(
      number: data.number.present ? data.number.value : this.number,
      element: data.element.present ? data.element.value : this.element,
      payload: data.payload.present ? data.payload.value : this.payload,
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingEdit(')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('workspaceId: $workspaceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(number, element, payload, workspaceId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingEdit &&
          other.number == this.number &&
          other.element == this.element &&
          other.payload == this.payload &&
          other.workspaceId == this.workspaceId);
}

class PendingEditsCompanion extends UpdateCompanion<PendingEdit> {
  final Value<int> number;
  final Value<String> element;
  final Value<String> payload;
  final Value<String> workspaceId;
  final Value<int> rowid;
  const PendingEditsCompanion({
    this.number = const Value.absent(),
    this.element = const Value.absent(),
    this.payload = const Value.absent(),
    this.workspaceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingEditsCompanion.insert({
    required int number,
    required String element,
    required String payload,
    required String workspaceId,
    this.rowid = const Value.absent(),
  }) : number = Value(number),
       element = Value(element),
       payload = Value(payload),
       workspaceId = Value(workspaceId);
  static Insertable<PendingEdit> custom({
    Expression<int>? number,
    Expression<String>? element,
    Expression<String>? payload,
    Expression<String>? workspaceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (number != null) 'number': number,
      if (element != null) 'element': element,
      if (payload != null) 'payload': payload,
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingEditsCompanion copyWith({
    Value<int>? number,
    Value<String>? element,
    Value<String>? payload,
    Value<String>? workspaceId,
    Value<int>? rowid,
  }) {
    return PendingEditsCompanion(
      number: number ?? this.number,
      element: element ?? this.element,
      payload: payload ?? this.payload,
      workspaceId: workspaceId ?? this.workspaceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (element.present) {
      map['element'] = Variable<String>(element.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingEditsCompanion(')
          ..write('number: $number, ')
          ..write('element: $element, ')
          ..write('payload: $payload, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ArchiveLinksTable extends ArchiveLinks
    with TableInfo<$ArchiveLinksTable, ArchiveLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArchiveLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (workspace_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _originalMeta = const VerificationMeta(
    'original',
  );
  @override
  late final GeneratedColumn<String> original = GeneratedColumn<String>(
    'original',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendingMeta = const VerificationMeta(
    'pending',
  );
  @override
  late final GeneratedColumn<String> pending = GeneratedColumn<String>(
    'pending',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expectedMeta = const VerificationMeta(
    'expected',
  );
  @override
  late final GeneratedColumn<String> expected = GeneratedColumn<String>(
    'expected',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    workspaceId,
    original,
    target,
    fingerprint,
    pending,
    expected,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'archive_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<ArchiveLink> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('original')) {
      context.handle(
        _originalMeta,
        original.isAcceptableOrUnknown(data['original']!, _originalMeta),
      );
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    }
    if (data.containsKey('pending')) {
      context.handle(
        _pendingMeta,
        pending.isAcceptableOrUnknown(data['pending']!, _pendingMeta),
      );
    }
    if (data.containsKey('expected')) {
      context.handle(
        _expectedMeta,
        expected.isAcceptableOrUnknown(data['expected']!, _expectedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId};
  @override
  ArchiveLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ArchiveLink(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      original: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original'],
      ),
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      ),
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      ),
      pending: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pending'],
      ),
      expected: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expected'],
      ),
    );
  }

  @override
  $ArchiveLinksTable createAlias(String alias) {
    return $ArchiveLinksTable(attachedDatabase, alias);
  }
}

class ArchiveLink extends DataClass implements Insertable<ArchiveLink> {
  final String workspaceId;
  final String? original;
  final String? target;
  final String? fingerprint;
  final String? pending;
  final String? expected;
  const ArchiveLink({
    required this.workspaceId,
    this.original,
    this.target,
    this.fingerprint,
    this.pending,
    this.expected,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    if (!nullToAbsent || original != null) {
      map['original'] = Variable<String>(original);
    }
    if (!nullToAbsent || target != null) {
      map['target'] = Variable<String>(target);
    }
    if (!nullToAbsent || fingerprint != null) {
      map['fingerprint'] = Variable<String>(fingerprint);
    }
    if (!nullToAbsent || pending != null) {
      map['pending'] = Variable<String>(pending);
    }
    if (!nullToAbsent || expected != null) {
      map['expected'] = Variable<String>(expected);
    }
    return map;
  }

  ArchiveLinksCompanion toCompanion(bool nullToAbsent) {
    return ArchiveLinksCompanion(
      workspaceId: Value(workspaceId),
      original: original == null && nullToAbsent
          ? const Value.absent()
          : Value(original),
      target: target == null && nullToAbsent
          ? const Value.absent()
          : Value(target),
      fingerprint: fingerprint == null && nullToAbsent
          ? const Value.absent()
          : Value(fingerprint),
      pending: pending == null && nullToAbsent
          ? const Value.absent()
          : Value(pending),
      expected: expected == null && nullToAbsent
          ? const Value.absent()
          : Value(expected),
    );
  }

  factory ArchiveLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ArchiveLink(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      original: serializer.fromJson<String?>(json['original']),
      target: serializer.fromJson<String?>(json['target']),
      fingerprint: serializer.fromJson<String?>(json['fingerprint']),
      pending: serializer.fromJson<String?>(json['pending']),
      expected: serializer.fromJson<String?>(json['expected']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'original': serializer.toJson<String?>(original),
      'target': serializer.toJson<String?>(target),
      'fingerprint': serializer.toJson<String?>(fingerprint),
      'pending': serializer.toJson<String?>(pending),
      'expected': serializer.toJson<String?>(expected),
    };
  }

  ArchiveLink copyWith({
    String? workspaceId,
    Value<String?> original = const Value.absent(),
    Value<String?> target = const Value.absent(),
    Value<String?> fingerprint = const Value.absent(),
    Value<String?> pending = const Value.absent(),
    Value<String?> expected = const Value.absent(),
  }) => ArchiveLink(
    workspaceId: workspaceId ?? this.workspaceId,
    original: original.present ? original.value : this.original,
    target: target.present ? target.value : this.target,
    fingerprint: fingerprint.present ? fingerprint.value : this.fingerprint,
    pending: pending.present ? pending.value : this.pending,
    expected: expected.present ? expected.value : this.expected,
  );
  ArchiveLink copyWithCompanion(ArchiveLinksCompanion data) {
    return ArchiveLink(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      original: data.original.present ? data.original.value : this.original,
      target: data.target.present ? data.target.value : this.target,
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
      pending: data.pending.present ? data.pending.value : this.pending,
      expected: data.expected.present ? data.expected.value : this.expected,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ArchiveLink(')
          ..write('workspaceId: $workspaceId, ')
          ..write('original: $original, ')
          ..write('target: $target, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('pending: $pending, ')
          ..write('expected: $expected')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    workspaceId,
    original,
    target,
    fingerprint,
    pending,
    expected,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ArchiveLink &&
          other.workspaceId == this.workspaceId &&
          other.original == this.original &&
          other.target == this.target &&
          other.fingerprint == this.fingerprint &&
          other.pending == this.pending &&
          other.expected == this.expected);
}

class ArchiveLinksCompanion extends UpdateCompanion<ArchiveLink> {
  final Value<String> workspaceId;
  final Value<String?> original;
  final Value<String?> target;
  final Value<String?> fingerprint;
  final Value<String?> pending;
  final Value<String?> expected;
  final Value<int> rowid;
  const ArchiveLinksCompanion({
    this.workspaceId = const Value.absent(),
    this.original = const Value.absent(),
    this.target = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.pending = const Value.absent(),
    this.expected = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArchiveLinksCompanion.insert({
    required String workspaceId,
    this.original = const Value.absent(),
    this.target = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.pending = const Value.absent(),
    this.expected = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId);
  static Insertable<ArchiveLink> custom({
    Expression<String>? workspaceId,
    Expression<String>? original,
    Expression<String>? target,
    Expression<String>? fingerprint,
    Expression<String>? pending,
    Expression<String>? expected,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (original != null) 'original': original,
      if (target != null) 'target': target,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (pending != null) 'pending': pending,
      if (expected != null) 'expected': expected,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArchiveLinksCompanion copyWith({
    Value<String>? workspaceId,
    Value<String?>? original,
    Value<String?>? target,
    Value<String?>? fingerprint,
    Value<String?>? pending,
    Value<String?>? expected,
    Value<int>? rowid,
  }) {
    return ArchiveLinksCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      original: original ?? this.original,
      target: target ?? this.target,
      fingerprint: fingerprint ?? this.fingerprint,
      pending: pending ?? this.pending,
      expected: expected ?? this.expected,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (original.present) {
      map['original'] = Variable<String>(original.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (pending.present) {
      map['pending'] = Variable<String>(pending.value);
    }
    if (expected.present) {
      map['expected'] = Variable<String>(expected.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArchiveLinksCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('original: $original, ')
          ..write('target: $target, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('pending: $pending, ')
          ..write('expected: $expected, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$WorkspaceDatabase extends GeneratedDatabase {
  _$WorkspaceDatabase(QueryExecutor e) : super(e);
  $WorkspaceDatabaseManager get managers => $WorkspaceDatabaseManager(this);
  late final $ProjectsTable projects = $ProjectsTable(this);
  late final $PagesTable pages = $PagesTable(this);
  late final $RecognitionSettingsTable recognitionSettings =
      $RecognitionSettingsTable(this);
  late final $RecognitionJobsTable recognitionJobs = $RecognitionJobsTable(
    this,
  );
  late final $RecognitionPagesTable recognitionPages = $RecognitionPagesTable(
    this,
  );
  late final $PagePublicationsTable pagePublications = $PagePublicationsTable(
    this,
  );
  late final $RecognitionCacheTable recognitionCache = $RecognitionCacheTable(
    this,
  );
  late final $RecognitionFontTrialsTable recognitionFontTrials =
      $RecognitionFontTrialsTable(this);
  late final $SystemsTable systems = $SystemsTable(this);
  late final $StavesTable staves = $StavesTable(this);
  late final $MeasuresTable measures = $MeasuresTable(this);
  late final $ChordsTable chords = $ChordsTable(this);
  late final $NotesTable notes = $NotesTable(this);
  late final $ContextEventsTable contextEvents = $ContextEventsTable(this);
  late final $CorrectionsTable corrections = $CorrectionsTable(this);
  late final $ReviewIssuesTable reviewIssues = $ReviewIssuesTable(this);
  late final $AnnotationsTable annotations = $AnnotationsTable(this);
  late final $AnnotationGroupsTable annotationGroups = $AnnotationGroupsTable(
    this,
  );
  late final $StylesTable styles = $StylesTable(this);
  late final $ProjectSettingsTable projectSettings = $ProjectSettingsTable(
    this,
  );
  late final $PageMasksTable pageMasks = $PageMasksTable(this);
  late final $EditLayersTable editLayers = $EditLayersTable(this);
  late final $PendingEditsTable pendingEdits = $PendingEditsTable(this);
  late final $ArchiveLinksTable archiveLinks = $ArchiveLinksTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    projects,
    pages,
    recognitionSettings,
    recognitionJobs,
    recognitionPages,
    pagePublications,
    recognitionCache,
    recognitionFontTrials,
    systems,
    staves,
    measures,
    chords,
    notes,
    contextEvents,
    corrections,
    reviewIssues,
    annotations,
    annotationGroups,
    styles,
    projectSettings,
    pageMasks,
    editLayers,
    pendingEdits,
    archiveLinks,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pages', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recognition_settings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recognition_jobs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recognition_pages', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('page_publications', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recognition_cache', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recognition_font_trials', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('systems', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('staves', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('measures', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('chords', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('context_events', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('corrections', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('review_issues', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('annotations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('annotation_groups', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('styles', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('project_settings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('page_masks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('edit_layers', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pending_edits', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('archive_links', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ProjectsTableCreateCompanionBuilder = ProjectsCompanion Function({
  required String workspaceId,
  required String projectId,
  required String name,
  required String digest,
  required String source,
  required int opened,
  Value<int> revision,
  Value<int?> archivedRevision,
  Value<int> rowid,
});
typedef $$ProjectsTableUpdateCompanionBuilder = ProjectsCompanion Function({
  Value<String> workspaceId,
  Value<String> projectId,
  Value<String> name,
  Value<String> digest,
  Value<String> source,
  Value<int> opened,
  Value<int> revision,
  Value<int?> archivedRevision,
  Value<int> rowid,
});

final class $$ProjectsTableReferences
    extends BaseReferences<_$WorkspaceDatabase, $ProjectsTable, Project> {
  $$ProjectsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PagesTable, List<Page>> _pagesRefsTable(
    _$WorkspaceDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.pages,
    aliasName: 'projects__workspace_id__pages__workspace_id',
  );

  $$PagesTableProcessedTableManager get pagesRefs {
    final manager = $$PagesTableTableManager($_db, $_db.pages).filter(
      (f) => f.workspaceId.workspaceId.sqlEquals(
        $_itemColumn<String>('workspace_id')!,
      ),
    );

    final cache = $_typedResult.readTableOrNull(_pagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $RecognitionSettingsTable,
    List<RecognitionSetting>
  >
  _recognitionSettingsRefsTable(_$WorkspaceDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.recognitionSettings,
        aliasName: 'projects__workspace_id__recognition_settings__workspace_id',
      );

  $$RecognitionSettingsTableProcessedTableManager get recognitionSettingsRefs {
    final manager =
        $$RecognitionSettingsTableTableManager(
          $_db,
          $_db.recognitionSettings,
        ).filter(
          (f) => f.workspaceId.workspaceId.sqlEquals(
            $_itemColumn<String>('workspace_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _recognitionSettingsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecognitionJobsTable, List<RecognitionJob>>
  _recognitionJobsRefsTable(_$WorkspaceDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.recognitionJobs,
        aliasName: 'projects__workspace_id__recognition_jobs__workspace_id',
      );

  $$RecognitionJobsTableProcessedTableManager get recognitionJobsRefs {
    final manager =
        $$RecognitionJobsTableTableManager($_db, $_db.recognitionJobs).filter(
          (f) => f.workspaceId.workspaceId.sqlEquals(
            $_itemColumn<String>('workspace_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _recognitionJobsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecognitionPagesTable, List<RecognitionPage>>
  _recognitionPagesRefsTable(_$WorkspaceDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.recognitionPages,
        aliasName: 'projects__workspace_id__recognition_pages__workspace_id',
      );

  $$RecognitionPagesTableProcessedTableManager get recognitionPagesRefs {
    final manager =
        $$RecognitionPagesTableTableManager($_db, $_db.recognitionPages).filter(
          (f) => f.workspaceId.workspaceId.sqlEquals(
            $_itemColumn<String>('workspace_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _recognitionPagesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PagePublicationsTable, List<PagePublication>>
  _pagePublicationsRefsTable(_$WorkspaceDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.pagePublications,
        aliasName: 'projects__workspace_id__page_publications__workspace_id',
      );

  $$PagePublicationsTableProcessedTableManager get pagePublicationsRefs {
    final manager =
        $$PagePublicationsTableTableManager($_db, $_db.pagePublications).filter(
          (f) => f.workspaceId.workspaceId.sqlEquals(
            $_itemColumn<String>('workspace_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _pagePublicationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecognitionCacheTable, List<RecognitionCacheData>>
  _recognitionCacheRefsTable(_$WorkspaceDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.recognitionCache,
        aliasName: 'projects__workspace_id__recognition_cache__workspace_id',
      );

  $$RecognitionCacheTableProcessedTableManager get recognitionCacheRefs {
    final manager =
        $$RecognitionCacheTableTableManager($_db, $_db.recognitionCache).filter(
          (f) => f.workspaceId.workspaceId.sqlEquals(
            $_itemColumn<String>('workspace_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _recognitionCacheRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $RecognitionFontTrialsTable,
    List<RecognitionFontTrial>
  >
  _recognitionFontTrialsRefsTable(_$WorkspaceDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.recognitionFontTrials,
        aliasName:
            'projects__workspace_id__recognition_font_trials__workspace_id',
      );

  $$RecognitionFontTrialsTableProcessedTableManager
  get recognitionFontTrialsRefs {
    final manager =
        $$RecognitionFontTrialsTableTableManager(
          $_db,
          $_db.recognitionFontTrials,
        ).filter(
          (f) => f.workspaceId.workspaceId.sqlEquals(
            $_itemColumn<String>('workspace_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _recognitionFontTrialsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SystemsTable, List<System>> _systemsRefsTable(
    _$WorkspaceDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.systems,
    aliasName: 'projects__workspace_id__systems__workspace_id',
  );

  $$SystemsTableProcessedTableManager get systemsRefs {
    final manager = $$SystemsTableTableManager($_db, $_db.systems).filter(
      (f) => f.workspaceId.workspaceId.sqlEquals(
        $_itemColumn<String>('workspace_id')!,
      ),
    );

    final cache = $_typedResult.readTableOrNull(_systemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StavesTable, List<Stave>> _stavesRefsTable(
    _$WorkspaceDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.staves,
    aliasName: 'projects__workspace_id__staves__workspace_id',
  );

  $$StavesTableProcessedTableManager get stavesRefs {
    final manager = $$StavesTableTableManager($_db, $_db.staves).filter(
      (f) => f.workspaceId.workspaceId.sqlEquals(
        $_itemColumn<String>('workspace_id')!,
      ),
    );

    final cache = $_typedResult.readTableOrNull(_stavesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MeasuresTable, List<Measure>> _measuresRefsTable(
    _$WorkspaceDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.measures,
    aliasName: 'projects__workspace_id__measures__workspace_id',
  );

  $$MeasuresTableProcessedTableManager get measuresRefs {
    final manager = $$MeasuresTableTableManager($_db, $_db.measures).filter(
      (f) => f.workspaceId.workspaceId.sqlEquals(
        $_itemColumn<String>('workspace_id')!,
      ),
    );

    final cache = $_typedResult.readTableOrNull(_measuresRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ChordsTable, List<Chord>> _chordsRefsTable(
    _$WorkspaceDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.chords,
    aliasName: 'projects__workspace_id__chords__workspace_id',
  );

  $$ChordsTableProcessedTableManager get chordsRefs {
    final manager = $$ChordsTableTableManager($_db, $_db.chords).filter(
      (f) => f.workspaceId.workspaceId.sqlEquals(
        $_itemColumn<String>('workspace_id')!,
      ),
    );

    final cache = $_typedResult.readTableOrNull(_chordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NotesTable, List<Note>> _notesRefsTable(
    _$WorkspaceDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.notes,
    aliasName: 'projects__workspace_id__notes__workspace_id',
  );

  $$NotesTableProcessedTableManager get notesRefs {
    final manager = $$NotesTableTableManager($_db, $_db.notes).filter(
      (f) => f.workspaceId.workspaceId.sqlEquals(
        $_itemColumn<String>('workspace_id')!,
      ),
    );

    final cache = $_typedResult.readTableOrNull(_notesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ContextEventsTable, List<ContextEvent>>
  _contextEventsRefsTable(_$WorkspaceDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.contextEvents,
        aliasName: 'projects__workspace_id__context_events__workspace_id',
      );

  $$ContextEventsTableProcessedTableManager get contextEventsRefs {
    final manager = $$ContextEventsTableTableManager($_db, $_db.contextEvents)
        .filter(
          (f) => f.workspaceId.workspaceId.sqlEquals(
            $_itemColumn<String>('workspace_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(_contextEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CorrectionsTable, List<Correction>>
  _correctionsRefsTable(_$WorkspaceDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.corrections,
        aliasName: 'projects__workspace_id__corrections__workspace_id',
      );

  $$CorrectionsTableProcessedTableManager get correctionsRefs {
    final manager = $$CorrectionsTableTableManager($_db, $_db.corrections)
        .filter(
          (f) => f.workspaceId.workspaceId.sqlEquals(
            $_itemColumn<String>('workspace_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(_correctionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReviewIssuesTable, List<ReviewIssue>>
  _reviewIssuesRefsTable(_$WorkspaceDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.reviewIssues,
        aliasName: 'projects__workspace_id__review_issues__workspace_id',
      );

  $$ReviewIssuesTableProcessedTableManager get reviewIssuesRefs {
    final manager = $$ReviewIssuesTableTableManager($_db, $_db.reviewIssues)
        .filter(
          (f) => f.workspaceId.workspaceId.sqlEquals(
            $_itemColumn<String>('workspace_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(_reviewIssuesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AnnotationsTable, List<AnnotationRow>>
  _annotationsRefsTable(_$WorkspaceDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.annotations,
        aliasName: 'projects__workspace_id__annotations__workspace_id',
      );

  $$AnnotationsTableProcessedTableManager get annotationsRefs {
    final manager = $$AnnotationsTableTableManager($_db, $_db.annotations)
        .filter(
          (f) => f.workspaceId.workspaceId.sqlEquals(
            $_itemColumn<String>('workspace_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(_annotationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AnnotationGroupsTable, List<AnnotationGroup>>
  _annotationGroupsRefsTable(_$WorkspaceDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.annotationGroups,
        aliasName: 'projects__workspace_id__annotation_groups__workspace_id',
      );

  $$AnnotationGroupsTableProcessedTableManager get annotationGroupsRefs {
    final manager =
        $$AnnotationGroupsTableTableManager($_db, $_db.annotationGroups).filter(
          (f) => f.workspaceId.workspaceId.sqlEquals(
            $_itemColumn<String>('workspace_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _annotationGroupsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StylesTable, List<Style>> _stylesRefsTable(
    _$WorkspaceDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.styles,
    aliasName: 'projects__workspace_id__styles__workspace_id',
  );

  $$StylesTableProcessedTableManager get stylesRefs {
    final manager = $$StylesTableTableManager($_db, $_db.styles).filter(
      (f) => f.workspaceId.workspaceId.sqlEquals(
        $_itemColumn<String>('workspace_id')!,
      ),
    );

    final cache = $_typedResult.readTableOrNull(_stylesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ProjectSettingsTable, List<ProjectSetting>>
  _projectSettingsRefsTable(_$WorkspaceDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.projectSettings,
        aliasName: 'projects__workspace_id__project_settings__workspace_id',
      );

  $$ProjectSettingsTableProcessedTableManager get projectSettingsRefs {
    final manager =
        $$ProjectSettingsTableTableManager($_db, $_db.projectSettings).filter(
          (f) => f.workspaceId.workspaceId.sqlEquals(
            $_itemColumn<String>('workspace_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _projectSettingsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PageMasksTable, List<PageMask>>
  _pageMasksRefsTable(_$WorkspaceDatabase db) => MultiTypedResultKey.fromTable(
    db.pageMasks,
    aliasName: 'projects__workspace_id__page_masks__workspace_id',
  );

  $$PageMasksTableProcessedTableManager get pageMasksRefs {
    final manager = $$PageMasksTableTableManager($_db, $_db.pageMasks).filter(
      (f) => f.workspaceId.workspaceId.sqlEquals(
        $_itemColumn<String>('workspace_id')!,
      ),
    );

    final cache = $_typedResult.readTableOrNull(_pageMasksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EditLayersTable, List<EditLayer>>
  _editLayersRefsTable(_$WorkspaceDatabase db) => MultiTypedResultKey.fromTable(
    db.editLayers,
    aliasName: 'projects__workspace_id__edit_layers__workspace_id',
  );

  $$EditLayersTableProcessedTableManager get editLayersRefs {
    final manager = $$EditLayersTableTableManager($_db, $_db.editLayers).filter(
      (f) => f.workspaceId.workspaceId.sqlEquals(
        $_itemColumn<String>('workspace_id')!,
      ),
    );

    final cache = $_typedResult.readTableOrNull(_editLayersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PendingEditsTable, List<PendingEdit>>
  _pendingEditsRefsTable(_$WorkspaceDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.pendingEdits,
        aliasName: 'projects__workspace_id__pending_edits__workspace_id',
      );

  $$PendingEditsTableProcessedTableManager get pendingEditsRefs {
    final manager = $$PendingEditsTableTableManager($_db, $_db.pendingEdits)
        .filter(
          (f) => f.workspaceId.workspaceId.sqlEquals(
            $_itemColumn<String>('workspace_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(_pendingEditsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ArchiveLinksTable, List<ArchiveLink>>
  _archiveLinksRefsTable(_$WorkspaceDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.archiveLinks,
        aliasName: 'projects__workspace_id__archive_links__workspace_id',
      );

  $$ArchiveLinksTableProcessedTableManager get archiveLinksRefs {
    final manager = $$ArchiveLinksTableTableManager($_db, $_db.archiveLinks)
        .filter(
          (f) => f.workspaceId.workspaceId.sqlEquals(
            $_itemColumn<String>('workspace_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(_archiveLinksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProjectsTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $ProjectsTable> {
  $$ProjectsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get digest => $composableBuilder(
    column: $table.digest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get opened => $composableBuilder(
    column: $table.opened,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archivedRevision => $composableBuilder(
    column: $table.archivedRevision,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> pagesRefs(
    Expression<bool> Function($$PagesTableFilterComposer f) f,
  ) {
    final $$PagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.pages,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PagesTableFilterComposer(
            $db: $db,
            $table: $db.pages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recognitionSettingsRefs(
    Expression<bool> Function($$RecognitionSettingsTableFilterComposer f) f,
  ) {
    final $$RecognitionSettingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.recognitionSettings,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecognitionSettingsTableFilterComposer(
            $db: $db,
            $table: $db.recognitionSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recognitionJobsRefs(
    Expression<bool> Function($$RecognitionJobsTableFilterComposer f) f,
  ) {
    final $$RecognitionJobsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.recognitionJobs,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecognitionJobsTableFilterComposer(
            $db: $db,
            $table: $db.recognitionJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recognitionPagesRefs(
    Expression<bool> Function($$RecognitionPagesTableFilterComposer f) f,
  ) {
    final $$RecognitionPagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.recognitionPages,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecognitionPagesTableFilterComposer(
            $db: $db,
            $table: $db.recognitionPages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pagePublicationsRefs(
    Expression<bool> Function($$PagePublicationsTableFilterComposer f) f,
  ) {
    final $$PagePublicationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.pagePublications,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PagePublicationsTableFilterComposer(
            $db: $db,
            $table: $db.pagePublications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recognitionCacheRefs(
    Expression<bool> Function($$RecognitionCacheTableFilterComposer f) f,
  ) {
    final $$RecognitionCacheTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.recognitionCache,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecognitionCacheTableFilterComposer(
            $db: $db,
            $table: $db.recognitionCache,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recognitionFontTrialsRefs(
    Expression<bool> Function($$RecognitionFontTrialsTableFilterComposer f) f,
  ) {
    final $$RecognitionFontTrialsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.workspaceId,
          referencedTable: $db.recognitionFontTrials,
          getReferencedColumn: (t) => t.workspaceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecognitionFontTrialsTableFilterComposer(
                $db: $db,
                $table: $db.recognitionFontTrials,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> systemsRefs(
    Expression<bool> Function($$SystemsTableFilterComposer f) f,
  ) {
    final $$SystemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.systems,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemsTableFilterComposer(
            $db: $db,
            $table: $db.systems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> stavesRefs(
    Expression<bool> Function($$StavesTableFilterComposer f) f,
  ) {
    final $$StavesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.staves,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StavesTableFilterComposer(
            $db: $db,
            $table: $db.staves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> measuresRefs(
    Expression<bool> Function($$MeasuresTableFilterComposer f) f,
  ) {
    final $$MeasuresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.measures,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeasuresTableFilterComposer(
            $db: $db,
            $table: $db.measures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> chordsRefs(
    Expression<bool> Function($$ChordsTableFilterComposer f) f,
  ) {
    final $$ChordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.chords,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChordsTableFilterComposer(
            $db: $db,
            $table: $db.chords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> notesRefs(
    Expression<bool> Function($$NotesTableFilterComposer f) f,
  ) {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> contextEventsRefs(
    Expression<bool> Function($$ContextEventsTableFilterComposer f) f,
  ) {
    final $$ContextEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.contextEvents,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContextEventsTableFilterComposer(
            $db: $db,
            $table: $db.contextEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> correctionsRefs(
    Expression<bool> Function($$CorrectionsTableFilterComposer f) f,
  ) {
    final $$CorrectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.corrections,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CorrectionsTableFilterComposer(
            $db: $db,
            $table: $db.corrections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reviewIssuesRefs(
    Expression<bool> Function($$ReviewIssuesTableFilterComposer f) f,
  ) {
    final $$ReviewIssuesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.reviewIssues,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewIssuesTableFilterComposer(
            $db: $db,
            $table: $db.reviewIssues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> annotationsRefs(
    Expression<bool> Function($$AnnotationsTableFilterComposer f) f,
  ) {
    final $$AnnotationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.annotations,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnnotationsTableFilterComposer(
            $db: $db,
            $table: $db.annotations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> annotationGroupsRefs(
    Expression<bool> Function($$AnnotationGroupsTableFilterComposer f) f,
  ) {
    final $$AnnotationGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.annotationGroups,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnnotationGroupsTableFilterComposer(
            $db: $db,
            $table: $db.annotationGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> stylesRefs(
    Expression<bool> Function($$StylesTableFilterComposer f) f,
  ) {
    final $$StylesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.styles,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StylesTableFilterComposer(
            $db: $db,
            $table: $db.styles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> projectSettingsRefs(
    Expression<bool> Function($$ProjectSettingsTableFilterComposer f) f,
  ) {
    final $$ProjectSettingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projectSettings,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectSettingsTableFilterComposer(
            $db: $db,
            $table: $db.projectSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pageMasksRefs(
    Expression<bool> Function($$PageMasksTableFilterComposer f) f,
  ) {
    final $$PageMasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.pageMasks,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PageMasksTableFilterComposer(
            $db: $db,
            $table: $db.pageMasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> editLayersRefs(
    Expression<bool> Function($$EditLayersTableFilterComposer f) f,
  ) {
    final $$EditLayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.editLayers,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EditLayersTableFilterComposer(
            $db: $db,
            $table: $db.editLayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pendingEditsRefs(
    Expression<bool> Function($$PendingEditsTableFilterComposer f) f,
  ) {
    final $$PendingEditsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.pendingEdits,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PendingEditsTableFilterComposer(
            $db: $db,
            $table: $db.pendingEdits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> archiveLinksRefs(
    Expression<bool> Function($$ArchiveLinksTableFilterComposer f) f,
  ) {
    final $$ArchiveLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.archiveLinks,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArchiveLinksTableFilterComposer(
            $db: $db,
            $table: $db.archiveLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProjectsTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $ProjectsTable> {
  $$ProjectsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get digest => $composableBuilder(
    column: $table.digest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get opened => $composableBuilder(
    column: $table.opened,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archivedRevision => $composableBuilder(
    column: $table.archivedRevision,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProjectsTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $ProjectsTable> {
  $$ProjectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get digest =>
      $composableBuilder(column: $table.digest, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get opened =>
      $composableBuilder(column: $table.opened, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get archivedRevision => $composableBuilder(
    column: $table.archivedRevision,
    builder: (column) => column,
  );

  Expression<T> pagesRefs<T extends Object>(
    Expression<T> Function($$PagesTableAnnotationComposer a) f,
  ) {
    final $$PagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.pages,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PagesTableAnnotationComposer(
            $db: $db,
            $table: $db.pages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recognitionSettingsRefs<T extends Object>(
    Expression<T> Function($$RecognitionSettingsTableAnnotationComposer a) f,
  ) {
    final $$RecognitionSettingsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.workspaceId,
          referencedTable: $db.recognitionSettings,
          getReferencedColumn: (t) => t.workspaceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecognitionSettingsTableAnnotationComposer(
                $db: $db,
                $table: $db.recognitionSettings,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> recognitionJobsRefs<T extends Object>(
    Expression<T> Function($$RecognitionJobsTableAnnotationComposer a) f,
  ) {
    final $$RecognitionJobsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.recognitionJobs,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecognitionJobsTableAnnotationComposer(
            $db: $db,
            $table: $db.recognitionJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recognitionPagesRefs<T extends Object>(
    Expression<T> Function($$RecognitionPagesTableAnnotationComposer a) f,
  ) {
    final $$RecognitionPagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.recognitionPages,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecognitionPagesTableAnnotationComposer(
            $db: $db,
            $table: $db.recognitionPages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pagePublicationsRefs<T extends Object>(
    Expression<T> Function($$PagePublicationsTableAnnotationComposer a) f,
  ) {
    final $$PagePublicationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.pagePublications,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PagePublicationsTableAnnotationComposer(
            $db: $db,
            $table: $db.pagePublications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recognitionCacheRefs<T extends Object>(
    Expression<T> Function($$RecognitionCacheTableAnnotationComposer a) f,
  ) {
    final $$RecognitionCacheTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.recognitionCache,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecognitionCacheTableAnnotationComposer(
            $db: $db,
            $table: $db.recognitionCache,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recognitionFontTrialsRefs<T extends Object>(
    Expression<T> Function($$RecognitionFontTrialsTableAnnotationComposer a) f,
  ) {
    final $$RecognitionFontTrialsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.workspaceId,
          referencedTable: $db.recognitionFontTrials,
          getReferencedColumn: (t) => t.workspaceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecognitionFontTrialsTableAnnotationComposer(
                $db: $db,
                $table: $db.recognitionFontTrials,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> systemsRefs<T extends Object>(
    Expression<T> Function($$SystemsTableAnnotationComposer a) f,
  ) {
    final $$SystemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.systems,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SystemsTableAnnotationComposer(
            $db: $db,
            $table: $db.systems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> stavesRefs<T extends Object>(
    Expression<T> Function($$StavesTableAnnotationComposer a) f,
  ) {
    final $$StavesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.staves,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StavesTableAnnotationComposer(
            $db: $db,
            $table: $db.staves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> measuresRefs<T extends Object>(
    Expression<T> Function($$MeasuresTableAnnotationComposer a) f,
  ) {
    final $$MeasuresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.measures,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeasuresTableAnnotationComposer(
            $db: $db,
            $table: $db.measures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> chordsRefs<T extends Object>(
    Expression<T> Function($$ChordsTableAnnotationComposer a) f,
  ) {
    final $$ChordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.chords,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChordsTableAnnotationComposer(
            $db: $db,
            $table: $db.chords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> notesRefs<T extends Object>(
    Expression<T> Function($$NotesTableAnnotationComposer a) f,
  ) {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> contextEventsRefs<T extends Object>(
    Expression<T> Function($$ContextEventsTableAnnotationComposer a) f,
  ) {
    final $$ContextEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.contextEvents,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContextEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.contextEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> correctionsRefs<T extends Object>(
    Expression<T> Function($$CorrectionsTableAnnotationComposer a) f,
  ) {
    final $$CorrectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.corrections,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CorrectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.corrections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> reviewIssuesRefs<T extends Object>(
    Expression<T> Function($$ReviewIssuesTableAnnotationComposer a) f,
  ) {
    final $$ReviewIssuesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.reviewIssues,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewIssuesTableAnnotationComposer(
            $db: $db,
            $table: $db.reviewIssues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> annotationsRefs<T extends Object>(
    Expression<T> Function($$AnnotationsTableAnnotationComposer a) f,
  ) {
    final $$AnnotationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.annotations,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnnotationsTableAnnotationComposer(
            $db: $db,
            $table: $db.annotations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> annotationGroupsRefs<T extends Object>(
    Expression<T> Function($$AnnotationGroupsTableAnnotationComposer a) f,
  ) {
    final $$AnnotationGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.annotationGroups,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnnotationGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.annotationGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> stylesRefs<T extends Object>(
    Expression<T> Function($$StylesTableAnnotationComposer a) f,
  ) {
    final $$StylesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.styles,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StylesTableAnnotationComposer(
            $db: $db,
            $table: $db.styles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> projectSettingsRefs<T extends Object>(
    Expression<T> Function($$ProjectSettingsTableAnnotationComposer a) f,
  ) {
    final $$ProjectSettingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projectSettings,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectSettingsTableAnnotationComposer(
            $db: $db,
            $table: $db.projectSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pageMasksRefs<T extends Object>(
    Expression<T> Function($$PageMasksTableAnnotationComposer a) f,
  ) {
    final $$PageMasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.pageMasks,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PageMasksTableAnnotationComposer(
            $db: $db,
            $table: $db.pageMasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> editLayersRefs<T extends Object>(
    Expression<T> Function($$EditLayersTableAnnotationComposer a) f,
  ) {
    final $$EditLayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.editLayers,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EditLayersTableAnnotationComposer(
            $db: $db,
            $table: $db.editLayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pendingEditsRefs<T extends Object>(
    Expression<T> Function($$PendingEditsTableAnnotationComposer a) f,
  ) {
    final $$PendingEditsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.pendingEdits,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PendingEditsTableAnnotationComposer(
            $db: $db,
            $table: $db.pendingEdits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> archiveLinksRefs<T extends Object>(
    Expression<T> Function($$ArchiveLinksTableAnnotationComposer a) f,
  ) {
    final $$ArchiveLinksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.archiveLinks,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArchiveLinksTableAnnotationComposer(
            $db: $db,
            $table: $db.archiveLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProjectsTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $ProjectsTable,
          Project,
          $$ProjectsTableFilterComposer,
          $$ProjectsTableOrderingComposer,
          $$ProjectsTableAnnotationComposer,
          $$ProjectsTableCreateCompanionBuilder,
          $$ProjectsTableUpdateCompanionBuilder,
          (Project, $$ProjectsTableReferences),
          Project,
          PrefetchHooks Function({
            bool pagesRefs,
            bool recognitionSettingsRefs,
            bool recognitionJobsRefs,
            bool recognitionPagesRefs,
            bool pagePublicationsRefs,
            bool recognitionCacheRefs,
            bool recognitionFontTrialsRefs,
            bool systemsRefs,
            bool stavesRefs,
            bool measuresRefs,
            bool chordsRefs,
            bool notesRefs,
            bool contextEventsRefs,
            bool correctionsRefs,
            bool reviewIssuesRefs,
            bool annotationsRefs,
            bool annotationGroupsRefs,
            bool stylesRefs,
            bool projectSettingsRefs,
            bool pageMasksRefs,
            bool editLayersRefs,
            bool pendingEditsRefs,
            bool archiveLinksRefs,
          })
        > {
  $$ProjectsTableTableManager(_$WorkspaceDatabase db, $ProjectsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> digest = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> opened = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> archivedRevision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectsCompanion(
                workspaceId: workspaceId,
                projectId: projectId,
                name: name,
                digest: digest,
                source: source,
                opened: opened,
                revision: revision,
                archivedRevision: archivedRevision,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                required String projectId,
                required String name,
                required String digest,
                required String source,
                required int opened,
                Value<int> revision = const Value.absent(),
                Value<int?> archivedRevision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectsCompanion.insert(
                workspaceId: workspaceId,
                projectId: projectId,
                name: name,
                digest: digest,
                source: source,
                opened: opened,
                revision: revision,
                archivedRevision: archivedRevision,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProjectsTable, Project>(table),
                  $$ProjectsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                pagesRefs = false,
                recognitionSettingsRefs = false,
                recognitionJobsRefs = false,
                recognitionPagesRefs = false,
                pagePublicationsRefs = false,
                recognitionCacheRefs = false,
                recognitionFontTrialsRefs = false,
                systemsRefs = false,
                stavesRefs = false,
                measuresRefs = false,
                chordsRefs = false,
                notesRefs = false,
                contextEventsRefs = false,
                correctionsRefs = false,
                reviewIssuesRefs = false,
                annotationsRefs = false,
                annotationGroupsRefs = false,
                stylesRefs = false,
                projectSettingsRefs = false,
                pageMasksRefs = false,
                editLayersRefs = false,
                pendingEditsRefs = false,
                archiveLinksRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (pagesRefs) db.pages,
                    if (recognitionSettingsRefs) db.recognitionSettings,
                    if (recognitionJobsRefs) db.recognitionJobs,
                    if (recognitionPagesRefs) db.recognitionPages,
                    if (pagePublicationsRefs) db.pagePublications,
                    if (recognitionCacheRefs) db.recognitionCache,
                    if (recognitionFontTrialsRefs) db.recognitionFontTrials,
                    if (systemsRefs) db.systems,
                    if (stavesRefs) db.staves,
                    if (measuresRefs) db.measures,
                    if (chordsRefs) db.chords,
                    if (notesRefs) db.notes,
                    if (contextEventsRefs) db.contextEvents,
                    if (correctionsRefs) db.corrections,
                    if (reviewIssuesRefs) db.reviewIssues,
                    if (annotationsRefs) db.annotations,
                    if (annotationGroupsRefs) db.annotationGroups,
                    if (stylesRefs) db.styles,
                    if (projectSettingsRefs) db.projectSettings,
                    if (pageMasksRefs) db.pageMasks,
                    if (editLayersRefs) db.editLayers,
                    if (pendingEditsRefs) db.pendingEdits,
                    if (archiveLinksRefs) db.archiveLinks,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (pagesRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          Page,
                          $PagesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._pagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).pagesRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (recognitionSettingsRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          RecognitionSetting,
                          $RecognitionSettingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._recognitionSettingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).recognitionSettingsRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (recognitionJobsRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          RecognitionJob,
                          $RecognitionJobsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._recognitionJobsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).recognitionJobsRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (recognitionPagesRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          RecognitionPage,
                          $RecognitionPagesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._recognitionPagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).recognitionPagesRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (pagePublicationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          PagePublication,
                          $PagePublicationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._pagePublicationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).pagePublicationsRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (recognitionCacheRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          RecognitionCacheData,
                          $RecognitionCacheTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._recognitionCacheRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).recognitionCacheRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (recognitionFontTrialsRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          RecognitionFontTrial,
                          $RecognitionFontTrialsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._recognitionFontTrialsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).recognitionFontTrialsRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (systemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          System,
                          $SystemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._systemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).systemsRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (stavesRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          Stave,
                          $StavesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._stavesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).stavesRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (measuresRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          Measure,
                          $MeasuresTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._measuresRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).measuresRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (chordsRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          Chord,
                          $ChordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._chordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).chordsRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (notesRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          Note,
                          $NotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._notesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).notesRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (contextEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          ContextEvent,
                          $ContextEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._contextEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).contextEventsRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (correctionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          Correction,
                          $CorrectionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._correctionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).correctionsRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (reviewIssuesRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          ReviewIssue,
                          $ReviewIssuesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._reviewIssuesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).reviewIssuesRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (annotationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          AnnotationRow,
                          $AnnotationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._annotationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).annotationsRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (annotationGroupsRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          AnnotationGroup,
                          $AnnotationGroupsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._annotationGroupsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).annotationGroupsRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (stylesRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          Style,
                          $StylesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._stylesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).stylesRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (projectSettingsRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          ProjectSetting,
                          $ProjectSettingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._projectSettingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).projectSettingsRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (pageMasksRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          PageMask,
                          $PageMasksTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._pageMasksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).pageMasksRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (editLayersRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          EditLayer,
                          $EditLayersTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._editLayersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).editLayersRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (pendingEditsRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          PendingEdit,
                          $PendingEditsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._pendingEditsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).pendingEditsRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (archiveLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          ArchiveLink,
                          $ArchiveLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._archiveLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).archiveLinksRefs,
                          currentColumn: 'workspace_id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProjectsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $ProjectsTable,
      Project,
      $$ProjectsTableFilterComposer,
      $$ProjectsTableOrderingComposer,
      $$ProjectsTableAnnotationComposer,
      $$ProjectsTableCreateCompanionBuilder,
      $$ProjectsTableUpdateCompanionBuilder,
      (Project, $$ProjectsTableReferences),
      Project,
      PrefetchHooks Function({
        bool pagesRefs,
        bool recognitionSettingsRefs,
        bool recognitionJobsRefs,
        bool recognitionPagesRefs,
        bool pagePublicationsRefs,
        bool recognitionCacheRefs,
        bool recognitionFontTrialsRefs,
        bool systemsRefs,
        bool stavesRefs,
        bool measuresRefs,
        bool chordsRefs,
        bool notesRefs,
        bool contextEventsRefs,
        bool correctionsRefs,
        bool reviewIssuesRefs,
        bool annotationsRefs,
        bool annotationGroupsRefs,
        bool stylesRefs,
        bool projectSettingsRefs,
        bool pageMasksRefs,
        bool editLayersRefs,
        bool pendingEditsRefs,
        bool archiveLinksRefs,
      })
    >;
typedef $$PagesTableCreateCompanionBuilder = PagesCompanion Function({
  required String workspaceId,
  required int number,
  required double width,
  required double height,
  required int rotation,
  required double unit,
  required String mediaBox,
  required String cropBox,
  Value<int> rowid,
});
typedef $$PagesTableUpdateCompanionBuilder = PagesCompanion Function({
  Value<String> workspaceId,
  Value<int> number,
  Value<double> width,
  Value<double> height,
  Value<int> rotation,
  Value<double> unit,
  Value<String> mediaBox,
  Value<String> cropBox,
  Value<int> rowid,
});

final class $$PagesTableReferences
    extends BaseReferences<_$WorkspaceDatabase, $PagesTable, Page> {
  $$PagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) =>
      db.projects.createAlias('pages__workspace_id__projects__workspace_id');

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PagesTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $PagesTable> {
  $$PagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rotation => $composableBuilder(
    column: $table.rotation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaBox => $composableBuilder(
    column: $table.mediaBox,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cropBox => $composableBuilder(
    column: $table.cropBox,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PagesTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $PagesTable> {
  $$PagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rotation => $composableBuilder(
    column: $table.rotation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaBox => $composableBuilder(
    column: $table.mediaBox,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cropBox => $composableBuilder(
    column: $table.cropBox,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PagesTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $PagesTable> {
  $$PagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<double> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<double> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get rotation =>
      $composableBuilder(column: $table.rotation, builder: (column) => column);

  GeneratedColumn<double> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get mediaBox =>
      $composableBuilder(column: $table.mediaBox, builder: (column) => column);

  GeneratedColumn<String> get cropBox =>
      $composableBuilder(column: $table.cropBox, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PagesTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $PagesTable,
          Page,
          $$PagesTableFilterComposer,
          $$PagesTableOrderingComposer,
          $$PagesTableAnnotationComposer,
          $$PagesTableCreateCompanionBuilder,
          $$PagesTableUpdateCompanionBuilder,
          (Page, $$PagesTableReferences),
          Page,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$PagesTableTableManager(_$WorkspaceDatabase db, $PagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<double> width = const Value.absent(),
                Value<double> height = const Value.absent(),
                Value<int> rotation = const Value.absent(),
                Value<double> unit = const Value.absent(),
                Value<String> mediaBox = const Value.absent(),
                Value<String> cropBox = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PagesCompanion(
                workspaceId: workspaceId,
                number: number,
                width: width,
                height: height,
                rotation: rotation,
                unit: unit,
                mediaBox: mediaBox,
                cropBox: cropBox,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                required int number,
                required double width,
                required double height,
                required int rotation,
                required double unit,
                required String mediaBox,
                required String cropBox,
                Value<int> rowid = const Value.absent(),
              }) => PagesCompanion.insert(
                workspaceId: workspaceId,
                number: number,
                width: width,
                height: height,
                rotation: rotation,
                unit: unit,
                mediaBox: mediaBox,
                cropBox: cropBox,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PagesTable, Page>(table),
                  $$PagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$PagesTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$PagesTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PagesTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $PagesTable,
      Page,
      $$PagesTableFilterComposer,
      $$PagesTableOrderingComposer,
      $$PagesTableAnnotationComposer,
      $$PagesTableCreateCompanionBuilder,
      $$PagesTableUpdateCompanionBuilder,
      (Page, $$PagesTableReferences),
      Page,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$RecognitionSettingsTableCreateCompanionBuilder =
    RecognitionSettingsCompanion Function({
      required String workspaceId,
      required String settings,
      Value<int> rowid,
    });
typedef $$RecognitionSettingsTableUpdateCompanionBuilder =
    RecognitionSettingsCompanion Function({
      Value<String> workspaceId,
      Value<String> settings,
      Value<int> rowid,
    });

final class $$RecognitionSettingsTableReferences
    extends
        BaseReferences<
          _$WorkspaceDatabase,
          $RecognitionSettingsTable,
          RecognitionSetting
        > {
  $$RecognitionSettingsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) =>
      db.projects.createAlias(
        'recognition_settings__workspace_id__projects__workspace_id',
      );

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecognitionSettingsTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $RecognitionSettingsTable> {
  $$RecognitionSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get settings => $composableBuilder(
    column: $table.settings,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecognitionSettingsTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $RecognitionSettingsTable> {
  $$RecognitionSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get settings => $composableBuilder(
    column: $table.settings,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecognitionSettingsTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $RecognitionSettingsTable> {
  $$RecognitionSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get settings =>
      $composableBuilder(column: $table.settings, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecognitionSettingsTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $RecognitionSettingsTable,
          RecognitionSetting,
          $$RecognitionSettingsTableFilterComposer,
          $$RecognitionSettingsTableOrderingComposer,
          $$RecognitionSettingsTableAnnotationComposer,
          $$RecognitionSettingsTableCreateCompanionBuilder,
          $$RecognitionSettingsTableUpdateCompanionBuilder,
          (RecognitionSetting, $$RecognitionSettingsTableReferences),
          RecognitionSetting,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$RecognitionSettingsTableTableManager(
    _$WorkspaceDatabase db,
    $RecognitionSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecognitionSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecognitionSettingsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RecognitionSettingsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<String> settings = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecognitionSettingsCompanion(
                workspaceId: workspaceId,
                settings: settings,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                required String settings,
                Value<int> rowid = const Value.absent(),
              }) => RecognitionSettingsCompanion.insert(
                workspaceId: workspaceId,
                settings: settings,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecognitionSettingsTable, RecognitionSetting>(
                    table,
                  ),
                  $$RecognitionSettingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$RecognitionSettingsTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$RecognitionSettingsTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RecognitionSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $RecognitionSettingsTable,
      RecognitionSetting,
      $$RecognitionSettingsTableFilterComposer,
      $$RecognitionSettingsTableOrderingComposer,
      $$RecognitionSettingsTableAnnotationComposer,
      $$RecognitionSettingsTableCreateCompanionBuilder,
      $$RecognitionSettingsTableUpdateCompanionBuilder,
      (RecognitionSetting, $$RecognitionSettingsTableReferences),
      RecognitionSetting,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$RecognitionJobsTableCreateCompanionBuilder =
    RecognitionJobsCompanion Function({
      required String workspaceId,
      required String job,
      required String digest,
      required String settings,
      required String engine,
      required int created,
      required int revision,
      required String state,
      Value<int> rowid,
    });
typedef $$RecognitionJobsTableUpdateCompanionBuilder =
    RecognitionJobsCompanion Function({
      Value<String> workspaceId,
      Value<String> job,
      Value<String> digest,
      Value<String> settings,
      Value<String> engine,
      Value<int> created,
      Value<int> revision,
      Value<String> state,
      Value<int> rowid,
    });

final class $$RecognitionJobsTableReferences
    extends
        BaseReferences<
          _$WorkspaceDatabase,
          $RecognitionJobsTable,
          RecognitionJob
        > {
  $$RecognitionJobsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) => db.projects
      .createAlias('recognition_jobs__workspace_id__projects__workspace_id');

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecognitionJobsTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $RecognitionJobsTable> {
  $$RecognitionJobsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get digest => $composableBuilder(
    column: $table.digest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get settings => $composableBuilder(
    column: $table.settings,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get engine => $composableBuilder(
    column: $table.engine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecognitionJobsTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $RecognitionJobsTable> {
  $$RecognitionJobsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get digest => $composableBuilder(
    column: $table.digest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get settings => $composableBuilder(
    column: $table.settings,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get engine => $composableBuilder(
    column: $table.engine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecognitionJobsTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $RecognitionJobsTable> {
  $$RecognitionJobsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get job =>
      $composableBuilder(column: $table.job, builder: (column) => column);

  GeneratedColumn<String> get digest =>
      $composableBuilder(column: $table.digest, builder: (column) => column);

  GeneratedColumn<String> get settings =>
      $composableBuilder(column: $table.settings, builder: (column) => column);

  GeneratedColumn<String> get engine =>
      $composableBuilder(column: $table.engine, builder: (column) => column);

  GeneratedColumn<int> get created =>
      $composableBuilder(column: $table.created, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecognitionJobsTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $RecognitionJobsTable,
          RecognitionJob,
          $$RecognitionJobsTableFilterComposer,
          $$RecognitionJobsTableOrderingComposer,
          $$RecognitionJobsTableAnnotationComposer,
          $$RecognitionJobsTableCreateCompanionBuilder,
          $$RecognitionJobsTableUpdateCompanionBuilder,
          (RecognitionJob, $$RecognitionJobsTableReferences),
          RecognitionJob,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$RecognitionJobsTableTableManager(
    _$WorkspaceDatabase db,
    $RecognitionJobsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecognitionJobsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecognitionJobsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecognitionJobsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<String> job = const Value.absent(),
                Value<String> digest = const Value.absent(),
                Value<String> settings = const Value.absent(),
                Value<String> engine = const Value.absent(),
                Value<int> created = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecognitionJobsCompanion(
                workspaceId: workspaceId,
                job: job,
                digest: digest,
                settings: settings,
                engine: engine,
                created: created,
                revision: revision,
                state: state,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                required String job,
                required String digest,
                required String settings,
                required String engine,
                required int created,
                required int revision,
                required String state,
                Value<int> rowid = const Value.absent(),
              }) => RecognitionJobsCompanion.insert(
                workspaceId: workspaceId,
                job: job,
                digest: digest,
                settings: settings,
                engine: engine,
                created: created,
                revision: revision,
                state: state,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecognitionJobsTable, RecognitionJob>(table),
                  $$RecognitionJobsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$RecognitionJobsTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$RecognitionJobsTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RecognitionJobsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $RecognitionJobsTable,
      RecognitionJob,
      $$RecognitionJobsTableFilterComposer,
      $$RecognitionJobsTableOrderingComposer,
      $$RecognitionJobsTableAnnotationComposer,
      $$RecognitionJobsTableCreateCompanionBuilder,
      $$RecognitionJobsTableUpdateCompanionBuilder,
      (RecognitionJob, $$RecognitionJobsTableReferences),
      RecognitionJob,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$RecognitionPagesTableCreateCompanionBuilder =
    RecognitionPagesCompanion Function({
      required String workspaceId,
      required String job,
      required int number,
      required String mode,
      required String state,
      Value<String?> details,
      Value<String?> selected,
      Value<String?> reason,
      Value<String?> failure,
      Value<int> rowid,
    });
typedef $$RecognitionPagesTableUpdateCompanionBuilder =
    RecognitionPagesCompanion Function({
      Value<String> workspaceId,
      Value<String> job,
      Value<int> number,
      Value<String> mode,
      Value<String> state,
      Value<String?> details,
      Value<String?> selected,
      Value<String?> reason,
      Value<String?> failure,
      Value<int> rowid,
    });

final class $$RecognitionPagesTableReferences
    extends
        BaseReferences<
          _$WorkspaceDatabase,
          $RecognitionPagesTable,
          RecognitionPage
        > {
  $$RecognitionPagesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) => db.projects
      .createAlias('recognition_pages__workspace_id__projects__workspace_id');

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecognitionPagesTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $RecognitionPagesTable> {
  $$RecognitionPagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selected => $composableBuilder(
    column: $table.selected,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get failure => $composableBuilder(
    column: $table.failure,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecognitionPagesTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $RecognitionPagesTable> {
  $$RecognitionPagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selected => $composableBuilder(
    column: $table.selected,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get failure => $composableBuilder(
    column: $table.failure,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecognitionPagesTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $RecognitionPagesTable> {
  $$RecognitionPagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get job =>
      $composableBuilder(column: $table.job, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get details =>
      $composableBuilder(column: $table.details, builder: (column) => column);

  GeneratedColumn<String> get selected =>
      $composableBuilder(column: $table.selected, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get failure =>
      $composableBuilder(column: $table.failure, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecognitionPagesTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $RecognitionPagesTable,
          RecognitionPage,
          $$RecognitionPagesTableFilterComposer,
          $$RecognitionPagesTableOrderingComposer,
          $$RecognitionPagesTableAnnotationComposer,
          $$RecognitionPagesTableCreateCompanionBuilder,
          $$RecognitionPagesTableUpdateCompanionBuilder,
          (RecognitionPage, $$RecognitionPagesTableReferences),
          RecognitionPage,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$RecognitionPagesTableTableManager(
    _$WorkspaceDatabase db,
    $RecognitionPagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecognitionPagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecognitionPagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecognitionPagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<String> job = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String?> details = const Value.absent(),
                Value<String?> selected = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> failure = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecognitionPagesCompanion(
                workspaceId: workspaceId,
                job: job,
                number: number,
                mode: mode,
                state: state,
                details: details,
                selected: selected,
                reason: reason,
                failure: failure,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                required String job,
                required int number,
                required String mode,
                required String state,
                Value<String?> details = const Value.absent(),
                Value<String?> selected = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> failure = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecognitionPagesCompanion.insert(
                workspaceId: workspaceId,
                job: job,
                number: number,
                mode: mode,
                state: state,
                details: details,
                selected: selected,
                reason: reason,
                failure: failure,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecognitionPagesTable, RecognitionPage>(table),
                  $$RecognitionPagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$RecognitionPagesTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$RecognitionPagesTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RecognitionPagesTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $RecognitionPagesTable,
      RecognitionPage,
      $$RecognitionPagesTableFilterComposer,
      $$RecognitionPagesTableOrderingComposer,
      $$RecognitionPagesTableAnnotationComposer,
      $$RecognitionPagesTableCreateCompanionBuilder,
      $$RecognitionPagesTableUpdateCompanionBuilder,
      (RecognitionPage, $$RecognitionPagesTableReferences),
      RecognitionPage,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$PagePublicationsTableCreateCompanionBuilder =
    PagePublicationsCompanion Function({
      required String workspaceId,
      required int number,
      required String active,
      Value<String?> pending,
      Value<int> rowid,
    });
typedef $$PagePublicationsTableUpdateCompanionBuilder =
    PagePublicationsCompanion Function({
      Value<String> workspaceId,
      Value<int> number,
      Value<String> active,
      Value<String?> pending,
      Value<int> rowid,
    });

final class $$PagePublicationsTableReferences
    extends
        BaseReferences<
          _$WorkspaceDatabase,
          $PagePublicationsTable,
          PagePublication
        > {
  $$PagePublicationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) => db.projects
      .createAlias('page_publications__workspace_id__projects__workspace_id');

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PagePublicationsTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $PagePublicationsTable> {
  $$PagePublicationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pending => $composableBuilder(
    column: $table.pending,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PagePublicationsTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $PagePublicationsTable> {
  $$PagePublicationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pending => $composableBuilder(
    column: $table.pending,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PagePublicationsTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $PagePublicationsTable> {
  $$PagePublicationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<String> get pending =>
      $composableBuilder(column: $table.pending, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PagePublicationsTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $PagePublicationsTable,
          PagePublication,
          $$PagePublicationsTableFilterComposer,
          $$PagePublicationsTableOrderingComposer,
          $$PagePublicationsTableAnnotationComposer,
          $$PagePublicationsTableCreateCompanionBuilder,
          $$PagePublicationsTableUpdateCompanionBuilder,
          (PagePublication, $$PagePublicationsTableReferences),
          PagePublication,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$PagePublicationsTableTableManager(
    _$WorkspaceDatabase db,
    $PagePublicationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PagePublicationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PagePublicationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PagePublicationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> active = const Value.absent(),
                Value<String?> pending = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PagePublicationsCompanion(
                workspaceId: workspaceId,
                number: number,
                active: active,
                pending: pending,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                required int number,
                required String active,
                Value<String?> pending = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PagePublicationsCompanion.insert(
                workspaceId: workspaceId,
                number: number,
                active: active,
                pending: pending,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PagePublicationsTable, PagePublication>(table),
                  $$PagePublicationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$PagePublicationsTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$PagePublicationsTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PagePublicationsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $PagePublicationsTable,
      PagePublication,
      $$PagePublicationsTableFilterComposer,
      $$PagePublicationsTableOrderingComposer,
      $$PagePublicationsTableAnnotationComposer,
      $$PagePublicationsTableCreateCompanionBuilder,
      $$PagePublicationsTableUpdateCompanionBuilder,
      (PagePublication, $$PagePublicationsTableReferences),
      PagePublication,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$RecognitionCacheTableCreateCompanionBuilder =
    RecognitionCacheCompanion Function({
      required String workspaceId,
      required String fingerprint,
      required String raw,
      required String checksum,
      Value<int> rowid,
    });
typedef $$RecognitionCacheTableUpdateCompanionBuilder =
    RecognitionCacheCompanion Function({
      Value<String> workspaceId,
      Value<String> fingerprint,
      Value<String> raw,
      Value<String> checksum,
      Value<int> rowid,
    });

final class $$RecognitionCacheTableReferences
    extends
        BaseReferences<
          _$WorkspaceDatabase,
          $RecognitionCacheTable,
          RecognitionCacheData
        > {
  $$RecognitionCacheTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) => db.projects
      .createAlias('recognition_cache__workspace_id__projects__workspace_id');

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecognitionCacheTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $RecognitionCacheTable> {
  $$RecognitionCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get raw => $composableBuilder(
    column: $table.raw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checksum => $composableBuilder(
    column: $table.checksum,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecognitionCacheTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $RecognitionCacheTable> {
  $$RecognitionCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get raw => $composableBuilder(
    column: $table.raw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checksum => $composableBuilder(
    column: $table.checksum,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecognitionCacheTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $RecognitionCacheTable> {
  $$RecognitionCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get raw =>
      $composableBuilder(column: $table.raw, builder: (column) => column);

  GeneratedColumn<String> get checksum =>
      $composableBuilder(column: $table.checksum, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecognitionCacheTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $RecognitionCacheTable,
          RecognitionCacheData,
          $$RecognitionCacheTableFilterComposer,
          $$RecognitionCacheTableOrderingComposer,
          $$RecognitionCacheTableAnnotationComposer,
          $$RecognitionCacheTableCreateCompanionBuilder,
          $$RecognitionCacheTableUpdateCompanionBuilder,
          (RecognitionCacheData, $$RecognitionCacheTableReferences),
          RecognitionCacheData,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$RecognitionCacheTableTableManager(
    _$WorkspaceDatabase db,
    $RecognitionCacheTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecognitionCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecognitionCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecognitionCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<String> fingerprint = const Value.absent(),
                Value<String> raw = const Value.absent(),
                Value<String> checksum = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecognitionCacheCompanion(
                workspaceId: workspaceId,
                fingerprint: fingerprint,
                raw: raw,
                checksum: checksum,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                required String fingerprint,
                required String raw,
                required String checksum,
                Value<int> rowid = const Value.absent(),
              }) => RecognitionCacheCompanion.insert(
                workspaceId: workspaceId,
                fingerprint: fingerprint,
                raw: raw,
                checksum: checksum,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecognitionCacheTable, RecognitionCacheData>(
                    table,
                  ),
                  $$RecognitionCacheTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$RecognitionCacheTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$RecognitionCacheTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RecognitionCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $RecognitionCacheTable,
      RecognitionCacheData,
      $$RecognitionCacheTableFilterComposer,
      $$RecognitionCacheTableOrderingComposer,
      $$RecognitionCacheTableAnnotationComposer,
      $$RecognitionCacheTableCreateCompanionBuilder,
      $$RecognitionCacheTableUpdateCompanionBuilder,
      (RecognitionCacheData, $$RecognitionCacheTableReferences),
      RecognitionCacheData,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$RecognitionFontTrialsTableCreateCompanionBuilder =
    RecognitionFontTrialsCompanion Function({
      required String job,
      required int number,
      required String element,
      required String payload,
      required String workspaceId,
      Value<int> rowid,
    });
typedef $$RecognitionFontTrialsTableUpdateCompanionBuilder =
    RecognitionFontTrialsCompanion Function({
      Value<String> job,
      Value<int> number,
      Value<String> element,
      Value<String> payload,
      Value<String> workspaceId,
      Value<int> rowid,
    });

final class $$RecognitionFontTrialsTableReferences
    extends
        BaseReferences<
          _$WorkspaceDatabase,
          $RecognitionFontTrialsTable,
          RecognitionFontTrial
        > {
  $$RecognitionFontTrialsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) =>
      db.projects.createAlias(
        'recognition_font_trials__workspace_id__projects__workspace_id',
      );

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecognitionFontTrialsTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $RecognitionFontTrialsTable> {
  $$RecognitionFontTrialsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecognitionFontTrialsTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $RecognitionFontTrialsTable> {
  $$RecognitionFontTrialsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecognitionFontTrialsTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $RecognitionFontTrialsTable> {
  $$RecognitionFontTrialsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get job =>
      $composableBuilder(column: $table.job, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get element =>
      $composableBuilder(column: $table.element, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecognitionFontTrialsTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $RecognitionFontTrialsTable,
          RecognitionFontTrial,
          $$RecognitionFontTrialsTableFilterComposer,
          $$RecognitionFontTrialsTableOrderingComposer,
          $$RecognitionFontTrialsTableAnnotationComposer,
          $$RecognitionFontTrialsTableCreateCompanionBuilder,
          $$RecognitionFontTrialsTableUpdateCompanionBuilder,
          (RecognitionFontTrial, $$RecognitionFontTrialsTableReferences),
          RecognitionFontTrial,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$RecognitionFontTrialsTableTableManager(
    _$WorkspaceDatabase db,
    $RecognitionFontTrialsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecognitionFontTrialsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$RecognitionFontTrialsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RecognitionFontTrialsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> job = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> element = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> workspaceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecognitionFontTrialsCompanion(
                job: job,
                number: number,
                element: element,
                payload: payload,
                workspaceId: workspaceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String job,
                required int number,
                required String element,
                required String payload,
                required String workspaceId,
                Value<int> rowid = const Value.absent(),
              }) => RecognitionFontTrialsCompanion.insert(
                job: job,
                number: number,
                element: element,
                payload: payload,
                workspaceId: workspaceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $RecognitionFontTrialsTable,
                    RecognitionFontTrial
                  >(table),
                  $$RecognitionFontTrialsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$RecognitionFontTrialsTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$RecognitionFontTrialsTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RecognitionFontTrialsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $RecognitionFontTrialsTable,
      RecognitionFontTrial,
      $$RecognitionFontTrialsTableFilterComposer,
      $$RecognitionFontTrialsTableOrderingComposer,
      $$RecognitionFontTrialsTableAnnotationComposer,
      $$RecognitionFontTrialsTableCreateCompanionBuilder,
      $$RecognitionFontTrialsTableUpdateCompanionBuilder,
      (RecognitionFontTrial, $$RecognitionFontTrialsTableReferences),
      RecognitionFontTrial,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$SystemsTableCreateCompanionBuilder = SystemsCompanion Function({
  required String job,
  required int number,
  required String element,
  required String payload,
  required String workspaceId,
  Value<int> rowid,
});
typedef $$SystemsTableUpdateCompanionBuilder = SystemsCompanion Function({
  Value<String> job,
  Value<int> number,
  Value<String> element,
  Value<String> payload,
  Value<String> workspaceId,
  Value<int> rowid,
});

final class $$SystemsTableReferences
    extends BaseReferences<_$WorkspaceDatabase, $SystemsTable, System> {
  $$SystemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) =>
      db.projects.createAlias('systems__workspace_id__projects__workspace_id');

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SystemsTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $SystemsTable> {
  $$SystemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SystemsTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $SystemsTable> {
  $$SystemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SystemsTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $SystemsTable> {
  $$SystemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get job =>
      $composableBuilder(column: $table.job, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get element =>
      $composableBuilder(column: $table.element, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SystemsTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $SystemsTable,
          System,
          $$SystemsTableFilterComposer,
          $$SystemsTableOrderingComposer,
          $$SystemsTableAnnotationComposer,
          $$SystemsTableCreateCompanionBuilder,
          $$SystemsTableUpdateCompanionBuilder,
          (System, $$SystemsTableReferences),
          System,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$SystemsTableTableManager(_$WorkspaceDatabase db, $SystemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SystemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SystemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SystemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> job = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> element = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> workspaceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SystemsCompanion(
                job: job,
                number: number,
                element: element,
                payload: payload,
                workspaceId: workspaceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String job,
                required int number,
                required String element,
                required String payload,
                required String workspaceId,
                Value<int> rowid = const Value.absent(),
              }) => SystemsCompanion.insert(
                job: job,
                number: number,
                element: element,
                payload: payload,
                workspaceId: workspaceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SystemsTable, System>(table),
                  $$SystemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$SystemsTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$SystemsTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SystemsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $SystemsTable,
      System,
      $$SystemsTableFilterComposer,
      $$SystemsTableOrderingComposer,
      $$SystemsTableAnnotationComposer,
      $$SystemsTableCreateCompanionBuilder,
      $$SystemsTableUpdateCompanionBuilder,
      (System, $$SystemsTableReferences),
      System,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$StavesTableCreateCompanionBuilder = StavesCompanion Function({
  required String job,
  required int number,
  required String element,
  required String payload,
  required String workspaceId,
  Value<int> rowid,
});
typedef $$StavesTableUpdateCompanionBuilder = StavesCompanion Function({
  Value<String> job,
  Value<int> number,
  Value<String> element,
  Value<String> payload,
  Value<String> workspaceId,
  Value<int> rowid,
});

final class $$StavesTableReferences
    extends BaseReferences<_$WorkspaceDatabase, $StavesTable, Stave> {
  $$StavesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) =>
      db.projects.createAlias('staves__workspace_id__projects__workspace_id');

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StavesTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $StavesTable> {
  $$StavesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StavesTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $StavesTable> {
  $$StavesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StavesTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $StavesTable> {
  $$StavesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get job =>
      $composableBuilder(column: $table.job, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get element =>
      $composableBuilder(column: $table.element, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StavesTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $StavesTable,
          Stave,
          $$StavesTableFilterComposer,
          $$StavesTableOrderingComposer,
          $$StavesTableAnnotationComposer,
          $$StavesTableCreateCompanionBuilder,
          $$StavesTableUpdateCompanionBuilder,
          (Stave, $$StavesTableReferences),
          Stave,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$StavesTableTableManager(_$WorkspaceDatabase db, $StavesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StavesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StavesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StavesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> job = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> element = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> workspaceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StavesCompanion(
                job: job,
                number: number,
                element: element,
                payload: payload,
                workspaceId: workspaceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String job,
                required int number,
                required String element,
                required String payload,
                required String workspaceId,
                Value<int> rowid = const Value.absent(),
              }) => StavesCompanion.insert(
                job: job,
                number: number,
                element: element,
                payload: payload,
                workspaceId: workspaceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StavesTable, Stave>(table),
                  $$StavesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$StavesTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$StavesTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$StavesTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $StavesTable,
      Stave,
      $$StavesTableFilterComposer,
      $$StavesTableOrderingComposer,
      $$StavesTableAnnotationComposer,
      $$StavesTableCreateCompanionBuilder,
      $$StavesTableUpdateCompanionBuilder,
      (Stave, $$StavesTableReferences),
      Stave,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$MeasuresTableCreateCompanionBuilder = MeasuresCompanion Function({
  required String job,
  required int number,
  required String element,
  required String payload,
  required String workspaceId,
  Value<int> rowid,
});
typedef $$MeasuresTableUpdateCompanionBuilder = MeasuresCompanion Function({
  Value<String> job,
  Value<int> number,
  Value<String> element,
  Value<String> payload,
  Value<String> workspaceId,
  Value<int> rowid,
});

final class $$MeasuresTableReferences
    extends BaseReferences<_$WorkspaceDatabase, $MeasuresTable, Measure> {
  $$MeasuresTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) =>
      db.projects.createAlias('measures__workspace_id__projects__workspace_id');

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MeasuresTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $MeasuresTable> {
  $$MeasuresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MeasuresTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $MeasuresTable> {
  $$MeasuresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MeasuresTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $MeasuresTable> {
  $$MeasuresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get job =>
      $composableBuilder(column: $table.job, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get element =>
      $composableBuilder(column: $table.element, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MeasuresTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $MeasuresTable,
          Measure,
          $$MeasuresTableFilterComposer,
          $$MeasuresTableOrderingComposer,
          $$MeasuresTableAnnotationComposer,
          $$MeasuresTableCreateCompanionBuilder,
          $$MeasuresTableUpdateCompanionBuilder,
          (Measure, $$MeasuresTableReferences),
          Measure,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$MeasuresTableTableManager(_$WorkspaceDatabase db, $MeasuresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MeasuresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MeasuresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MeasuresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> job = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> element = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> workspaceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MeasuresCompanion(
                job: job,
                number: number,
                element: element,
                payload: payload,
                workspaceId: workspaceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String job,
                required int number,
                required String element,
                required String payload,
                required String workspaceId,
                Value<int> rowid = const Value.absent(),
              }) => MeasuresCompanion.insert(
                job: job,
                number: number,
                element: element,
                payload: payload,
                workspaceId: workspaceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MeasuresTable, Measure>(table),
                  $$MeasuresTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$MeasuresTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$MeasuresTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MeasuresTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $MeasuresTable,
      Measure,
      $$MeasuresTableFilterComposer,
      $$MeasuresTableOrderingComposer,
      $$MeasuresTableAnnotationComposer,
      $$MeasuresTableCreateCompanionBuilder,
      $$MeasuresTableUpdateCompanionBuilder,
      (Measure, $$MeasuresTableReferences),
      Measure,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$ChordsTableCreateCompanionBuilder = ChordsCompanion Function({
  required String job,
  required int number,
  required String element,
  required String payload,
  required String workspaceId,
  Value<int> rowid,
});
typedef $$ChordsTableUpdateCompanionBuilder = ChordsCompanion Function({
  Value<String> job,
  Value<int> number,
  Value<String> element,
  Value<String> payload,
  Value<String> workspaceId,
  Value<int> rowid,
});

final class $$ChordsTableReferences
    extends BaseReferences<_$WorkspaceDatabase, $ChordsTable, Chord> {
  $$ChordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) =>
      db.projects.createAlias('chords__workspace_id__projects__workspace_id');

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChordsTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $ChordsTable> {
  $$ChordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChordsTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $ChordsTable> {
  $$ChordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChordsTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $ChordsTable> {
  $$ChordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get job =>
      $composableBuilder(column: $table.job, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get element =>
      $composableBuilder(column: $table.element, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChordsTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $ChordsTable,
          Chord,
          $$ChordsTableFilterComposer,
          $$ChordsTableOrderingComposer,
          $$ChordsTableAnnotationComposer,
          $$ChordsTableCreateCompanionBuilder,
          $$ChordsTableUpdateCompanionBuilder,
          (Chord, $$ChordsTableReferences),
          Chord,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$ChordsTableTableManager(_$WorkspaceDatabase db, $ChordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> job = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> element = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> workspaceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChordsCompanion(
                job: job,
                number: number,
                element: element,
                payload: payload,
                workspaceId: workspaceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String job,
                required int number,
                required String element,
                required String payload,
                required String workspaceId,
                Value<int> rowid = const Value.absent(),
              }) => ChordsCompanion.insert(
                job: job,
                number: number,
                element: element,
                payload: payload,
                workspaceId: workspaceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChordsTable, Chord>(table),
                  $$ChordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$ChordsTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$ChordsTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ChordsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $ChordsTable,
      Chord,
      $$ChordsTableFilterComposer,
      $$ChordsTableOrderingComposer,
      $$ChordsTableAnnotationComposer,
      $$ChordsTableCreateCompanionBuilder,
      $$ChordsTableUpdateCompanionBuilder,
      (Chord, $$ChordsTableReferences),
      Chord,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$NotesTableCreateCompanionBuilder = NotesCompanion Function({
  required String job,
  required int number,
  required String element,
  required String payload,
  required String workspaceId,
  Value<int> rowid,
});
typedef $$NotesTableUpdateCompanionBuilder = NotesCompanion Function({
  Value<String> job,
  Value<int> number,
  Value<String> element,
  Value<String> payload,
  Value<String> workspaceId,
  Value<int> rowid,
});

final class $$NotesTableReferences
    extends BaseReferences<_$WorkspaceDatabase, $NotesTable, Note> {
  $$NotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) =>
      db.projects.createAlias('notes__workspace_id__projects__workspace_id');

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NotesTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $NotesTable> {
  $$NotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotesTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $NotesTable> {
  $$NotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotesTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $NotesTable> {
  $$NotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get job =>
      $composableBuilder(column: $table.job, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get element =>
      $composableBuilder(column: $table.element, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotesTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $NotesTable,
          Note,
          $$NotesTableFilterComposer,
          $$NotesTableOrderingComposer,
          $$NotesTableAnnotationComposer,
          $$NotesTableCreateCompanionBuilder,
          $$NotesTableUpdateCompanionBuilder,
          (Note, $$NotesTableReferences),
          Note,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$NotesTableTableManager(_$WorkspaceDatabase db, $NotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> job = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> element = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> workspaceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion(
                job: job,
                number: number,
                element: element,
                payload: payload,
                workspaceId: workspaceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String job,
                required int number,
                required String element,
                required String payload,
                required String workspaceId,
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion.insert(
                job: job,
                number: number,
                element: element,
                payload: payload,
                workspaceId: workspaceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotesTable, Note>(table),
                  $$NotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$NotesTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$NotesTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$NotesTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $NotesTable,
      Note,
      $$NotesTableFilterComposer,
      $$NotesTableOrderingComposer,
      $$NotesTableAnnotationComposer,
      $$NotesTableCreateCompanionBuilder,
      $$NotesTableUpdateCompanionBuilder,
      (Note, $$NotesTableReferences),
      Note,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$ContextEventsTableCreateCompanionBuilder =
    ContextEventsCompanion Function({
      required String workspaceId,
      Value<int?> staff,
      Value<int?> bar,
      required int revision,
      required String job,
      required int number,
      required String element,
      required String payload,
      Value<int> rowid,
    });
typedef $$ContextEventsTableUpdateCompanionBuilder =
    ContextEventsCompanion Function({
      Value<String> workspaceId,
      Value<int?> staff,
      Value<int?> bar,
      Value<int> revision,
      Value<String> job,
      Value<int> number,
      Value<String> element,
      Value<String> payload,
      Value<int> rowid,
    });

final class $$ContextEventsTableReferences
    extends
        BaseReferences<_$WorkspaceDatabase, $ContextEventsTable, ContextEvent> {
  $$ContextEventsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) => db.projects
      .createAlias('context_events__workspace_id__projects__workspace_id');

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ContextEventsTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $ContextEventsTable> {
  $$ContextEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get staff => $composableBuilder(
    column: $table.staff,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bar => $composableBuilder(
    column: $table.bar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContextEventsTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $ContextEventsTable> {
  $$ContextEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get staff => $composableBuilder(
    column: $table.staff,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bar => $composableBuilder(
    column: $table.bar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContextEventsTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $ContextEventsTable> {
  $$ContextEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get staff =>
      $composableBuilder(column: $table.staff, builder: (column) => column);

  GeneratedColumn<int> get bar =>
      $composableBuilder(column: $table.bar, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get job =>
      $composableBuilder(column: $table.job, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get element =>
      $composableBuilder(column: $table.element, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContextEventsTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $ContextEventsTable,
          ContextEvent,
          $$ContextEventsTableFilterComposer,
          $$ContextEventsTableOrderingComposer,
          $$ContextEventsTableAnnotationComposer,
          $$ContextEventsTableCreateCompanionBuilder,
          $$ContextEventsTableUpdateCompanionBuilder,
          (ContextEvent, $$ContextEventsTableReferences),
          ContextEvent,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$ContextEventsTableTableManager(
    _$WorkspaceDatabase db,
    $ContextEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContextEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContextEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContextEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<int?> staff = const Value.absent(),
                Value<int?> bar = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> job = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> element = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContextEventsCompanion(
                workspaceId: workspaceId,
                staff: staff,
                bar: bar,
                revision: revision,
                job: job,
                number: number,
                element: element,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                Value<int?> staff = const Value.absent(),
                Value<int?> bar = const Value.absent(),
                required int revision,
                required String job,
                required int number,
                required String element,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => ContextEventsCompanion.insert(
                workspaceId: workspaceId,
                staff: staff,
                bar: bar,
                revision: revision,
                job: job,
                number: number,
                element: element,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContextEventsTable, ContextEvent>(table),
                  $$ContextEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$ContextEventsTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$ContextEventsTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ContextEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $ContextEventsTable,
      ContextEvent,
      $$ContextEventsTableFilterComposer,
      $$ContextEventsTableOrderingComposer,
      $$ContextEventsTableAnnotationComposer,
      $$ContextEventsTableCreateCompanionBuilder,
      $$ContextEventsTableUpdateCompanionBuilder,
      (ContextEvent, $$ContextEventsTableReferences),
      ContextEvent,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$CorrectionsTableCreateCompanionBuilder =
    CorrectionsCompanion Function({
      required String workspaceId,
      Value<int?> staff,
      Value<int?> bar,
      required int revision,
      required String job,
      required int number,
      required String element,
      required String payload,
      Value<int> rowid,
    });
typedef $$CorrectionsTableUpdateCompanionBuilder =
    CorrectionsCompanion Function({
      Value<String> workspaceId,
      Value<int?> staff,
      Value<int?> bar,
      Value<int> revision,
      Value<String> job,
      Value<int> number,
      Value<String> element,
      Value<String> payload,
      Value<int> rowid,
    });

final class $$CorrectionsTableReferences
    extends BaseReferences<_$WorkspaceDatabase, $CorrectionsTable, Correction> {
  $$CorrectionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) => db.projects
      .createAlias('corrections__workspace_id__projects__workspace_id');

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CorrectionsTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $CorrectionsTable> {
  $$CorrectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get staff => $composableBuilder(
    column: $table.staff,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bar => $composableBuilder(
    column: $table.bar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CorrectionsTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $CorrectionsTable> {
  $$CorrectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get staff => $composableBuilder(
    column: $table.staff,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bar => $composableBuilder(
    column: $table.bar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CorrectionsTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $CorrectionsTable> {
  $$CorrectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get staff =>
      $composableBuilder(column: $table.staff, builder: (column) => column);

  GeneratedColumn<int> get bar =>
      $composableBuilder(column: $table.bar, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get job =>
      $composableBuilder(column: $table.job, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get element =>
      $composableBuilder(column: $table.element, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CorrectionsTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $CorrectionsTable,
          Correction,
          $$CorrectionsTableFilterComposer,
          $$CorrectionsTableOrderingComposer,
          $$CorrectionsTableAnnotationComposer,
          $$CorrectionsTableCreateCompanionBuilder,
          $$CorrectionsTableUpdateCompanionBuilder,
          (Correction, $$CorrectionsTableReferences),
          Correction,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$CorrectionsTableTableManager(
    _$WorkspaceDatabase db,
    $CorrectionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CorrectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CorrectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CorrectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<int?> staff = const Value.absent(),
                Value<int?> bar = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> job = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> element = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CorrectionsCompanion(
                workspaceId: workspaceId,
                staff: staff,
                bar: bar,
                revision: revision,
                job: job,
                number: number,
                element: element,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                Value<int?> staff = const Value.absent(),
                Value<int?> bar = const Value.absent(),
                required int revision,
                required String job,
                required int number,
                required String element,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => CorrectionsCompanion.insert(
                workspaceId: workspaceId,
                staff: staff,
                bar: bar,
                revision: revision,
                job: job,
                number: number,
                element: element,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CorrectionsTable, Correction>(table),
                  $$CorrectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$CorrectionsTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$CorrectionsTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CorrectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $CorrectionsTable,
      Correction,
      $$CorrectionsTableFilterComposer,
      $$CorrectionsTableOrderingComposer,
      $$CorrectionsTableAnnotationComposer,
      $$CorrectionsTableCreateCompanionBuilder,
      $$CorrectionsTableUpdateCompanionBuilder,
      (Correction, $$CorrectionsTableReferences),
      Correction,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$ReviewIssuesTableCreateCompanionBuilder =
    ReviewIssuesCompanion Function({
      required String workspaceId,
      Value<int?> staff,
      Value<int?> bar,
      required int revision,
      required String job,
      required int number,
      required String element,
      required String payload,
      required String kind,
      required String noteId,
      Value<int> rowid,
    });
typedef $$ReviewIssuesTableUpdateCompanionBuilder =
    ReviewIssuesCompanion Function({
      Value<String> workspaceId,
      Value<int?> staff,
      Value<int?> bar,
      Value<int> revision,
      Value<String> job,
      Value<int> number,
      Value<String> element,
      Value<String> payload,
      Value<String> kind,
      Value<String> noteId,
      Value<int> rowid,
    });

final class $$ReviewIssuesTableReferences
    extends
        BaseReferences<_$WorkspaceDatabase, $ReviewIssuesTable, ReviewIssue> {
  $$ReviewIssuesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) => db.projects
      .createAlias('review_issues__workspace_id__projects__workspace_id');

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReviewIssuesTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $ReviewIssuesTable> {
  $$ReviewIssuesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get staff => $composableBuilder(
    column: $table.staff,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bar => $composableBuilder(
    column: $table.bar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewIssuesTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $ReviewIssuesTable> {
  $$ReviewIssuesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get staff => $composableBuilder(
    column: $table.staff,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bar => $composableBuilder(
    column: $table.bar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewIssuesTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $ReviewIssuesTable> {
  $$ReviewIssuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get staff =>
      $composableBuilder(column: $table.staff, builder: (column) => column);

  GeneratedColumn<int> get bar =>
      $composableBuilder(column: $table.bar, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get job =>
      $composableBuilder(column: $table.job, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get element =>
      $composableBuilder(column: $table.element, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewIssuesTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $ReviewIssuesTable,
          ReviewIssue,
          $$ReviewIssuesTableFilterComposer,
          $$ReviewIssuesTableOrderingComposer,
          $$ReviewIssuesTableAnnotationComposer,
          $$ReviewIssuesTableCreateCompanionBuilder,
          $$ReviewIssuesTableUpdateCompanionBuilder,
          (ReviewIssue, $$ReviewIssuesTableReferences),
          ReviewIssue,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$ReviewIssuesTableTableManager(
    _$WorkspaceDatabase db,
    $ReviewIssuesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewIssuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewIssuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewIssuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<int?> staff = const Value.absent(),
                Value<int?> bar = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> job = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> element = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> noteId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewIssuesCompanion(
                workspaceId: workspaceId,
                staff: staff,
                bar: bar,
                revision: revision,
                job: job,
                number: number,
                element: element,
                payload: payload,
                kind: kind,
                noteId: noteId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                Value<int?> staff = const Value.absent(),
                Value<int?> bar = const Value.absent(),
                required int revision,
                required String job,
                required int number,
                required String element,
                required String payload,
                required String kind,
                required String noteId,
                Value<int> rowid = const Value.absent(),
              }) => ReviewIssuesCompanion.insert(
                workspaceId: workspaceId,
                staff: staff,
                bar: bar,
                revision: revision,
                job: job,
                number: number,
                element: element,
                payload: payload,
                kind: kind,
                noteId: noteId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewIssuesTable, ReviewIssue>(table),
                  $$ReviewIssuesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$ReviewIssuesTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$ReviewIssuesTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReviewIssuesTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $ReviewIssuesTable,
      ReviewIssue,
      $$ReviewIssuesTableFilterComposer,
      $$ReviewIssuesTableOrderingComposer,
      $$ReviewIssuesTableAnnotationComposer,
      $$ReviewIssuesTableCreateCompanionBuilder,
      $$ReviewIssuesTableUpdateCompanionBuilder,
      (ReviewIssue, $$ReviewIssuesTableReferences),
      ReviewIssue,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$AnnotationsTableCreateCompanionBuilder =
    AnnotationsCompanion Function({
      required String workspaceId,
      Value<int?> staff,
      Value<int?> bar,
      required int revision,
      required String job,
      required int number,
      required String element,
      required String payload,
      required String groupId,
      required int ordinal,
      Value<int> rowid,
    });
typedef $$AnnotationsTableUpdateCompanionBuilder =
    AnnotationsCompanion Function({
      Value<String> workspaceId,
      Value<int?> staff,
      Value<int?> bar,
      Value<int> revision,
      Value<String> job,
      Value<int> number,
      Value<String> element,
      Value<String> payload,
      Value<String> groupId,
      Value<int> ordinal,
      Value<int> rowid,
    });

final class $$AnnotationsTableReferences
    extends
        BaseReferences<_$WorkspaceDatabase, $AnnotationsTable, AnnotationRow> {
  $$AnnotationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) => db.projects
      .createAlias('annotations__workspace_id__projects__workspace_id');

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AnnotationsTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $AnnotationsTable> {
  $$AnnotationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get staff => $composableBuilder(
    column: $table.staff,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bar => $composableBuilder(
    column: $table.bar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ordinal => $composableBuilder(
    column: $table.ordinal,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnnotationsTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $AnnotationsTable> {
  $$AnnotationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get staff => $composableBuilder(
    column: $table.staff,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bar => $composableBuilder(
    column: $table.bar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ordinal => $composableBuilder(
    column: $table.ordinal,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnnotationsTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $AnnotationsTable> {
  $$AnnotationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get staff =>
      $composableBuilder(column: $table.staff, builder: (column) => column);

  GeneratedColumn<int> get bar =>
      $composableBuilder(column: $table.bar, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get job =>
      $composableBuilder(column: $table.job, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get element =>
      $composableBuilder(column: $table.element, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<int> get ordinal =>
      $composableBuilder(column: $table.ordinal, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnnotationsTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $AnnotationsTable,
          AnnotationRow,
          $$AnnotationsTableFilterComposer,
          $$AnnotationsTableOrderingComposer,
          $$AnnotationsTableAnnotationComposer,
          $$AnnotationsTableCreateCompanionBuilder,
          $$AnnotationsTableUpdateCompanionBuilder,
          (AnnotationRow, $$AnnotationsTableReferences),
          AnnotationRow,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$AnnotationsTableTableManager(
    _$WorkspaceDatabase db,
    $AnnotationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnnotationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnnotationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnnotationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<int?> staff = const Value.absent(),
                Value<int?> bar = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> job = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> element = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<int> ordinal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnnotationsCompanion(
                workspaceId: workspaceId,
                staff: staff,
                bar: bar,
                revision: revision,
                job: job,
                number: number,
                element: element,
                payload: payload,
                groupId: groupId,
                ordinal: ordinal,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                Value<int?> staff = const Value.absent(),
                Value<int?> bar = const Value.absent(),
                required int revision,
                required String job,
                required int number,
                required String element,
                required String payload,
                required String groupId,
                required int ordinal,
                Value<int> rowid = const Value.absent(),
              }) => AnnotationsCompanion.insert(
                workspaceId: workspaceId,
                staff: staff,
                bar: bar,
                revision: revision,
                job: job,
                number: number,
                element: element,
                payload: payload,
                groupId: groupId,
                ordinal: ordinal,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnnotationsTable, AnnotationRow>(table),
                  $$AnnotationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$AnnotationsTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$AnnotationsTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AnnotationsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $AnnotationsTable,
      AnnotationRow,
      $$AnnotationsTableFilterComposer,
      $$AnnotationsTableOrderingComposer,
      $$AnnotationsTableAnnotationComposer,
      $$AnnotationsTableCreateCompanionBuilder,
      $$AnnotationsTableUpdateCompanionBuilder,
      (AnnotationRow, $$AnnotationsTableReferences),
      AnnotationRow,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$AnnotationGroupsTableCreateCompanionBuilder =
    AnnotationGroupsCompanion Function({
      required String workspaceId,
      Value<int?> staff,
      Value<int?> bar,
      required int revision,
      required String job,
      required int number,
      required String element,
      required String payload,
      Value<int> rowid,
    });
typedef $$AnnotationGroupsTableUpdateCompanionBuilder =
    AnnotationGroupsCompanion Function({
      Value<String> workspaceId,
      Value<int?> staff,
      Value<int?> bar,
      Value<int> revision,
      Value<String> job,
      Value<int> number,
      Value<String> element,
      Value<String> payload,
      Value<int> rowid,
    });

final class $$AnnotationGroupsTableReferences
    extends
        BaseReferences<
          _$WorkspaceDatabase,
          $AnnotationGroupsTable,
          AnnotationGroup
        > {
  $$AnnotationGroupsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) => db.projects
      .createAlias('annotation_groups__workspace_id__projects__workspace_id');

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AnnotationGroupsTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $AnnotationGroupsTable> {
  $$AnnotationGroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get staff => $composableBuilder(
    column: $table.staff,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bar => $composableBuilder(
    column: $table.bar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnnotationGroupsTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $AnnotationGroupsTable> {
  $$AnnotationGroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get staff => $composableBuilder(
    column: $table.staff,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bar => $composableBuilder(
    column: $table.bar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnnotationGroupsTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $AnnotationGroupsTable> {
  $$AnnotationGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get staff =>
      $composableBuilder(column: $table.staff, builder: (column) => column);

  GeneratedColumn<int> get bar =>
      $composableBuilder(column: $table.bar, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get job =>
      $composableBuilder(column: $table.job, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get element =>
      $composableBuilder(column: $table.element, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnnotationGroupsTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $AnnotationGroupsTable,
          AnnotationGroup,
          $$AnnotationGroupsTableFilterComposer,
          $$AnnotationGroupsTableOrderingComposer,
          $$AnnotationGroupsTableAnnotationComposer,
          $$AnnotationGroupsTableCreateCompanionBuilder,
          $$AnnotationGroupsTableUpdateCompanionBuilder,
          (AnnotationGroup, $$AnnotationGroupsTableReferences),
          AnnotationGroup,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$AnnotationGroupsTableTableManager(
    _$WorkspaceDatabase db,
    $AnnotationGroupsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnnotationGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnnotationGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnnotationGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<int?> staff = const Value.absent(),
                Value<int?> bar = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> job = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> element = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnnotationGroupsCompanion(
                workspaceId: workspaceId,
                staff: staff,
                bar: bar,
                revision: revision,
                job: job,
                number: number,
                element: element,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                Value<int?> staff = const Value.absent(),
                Value<int?> bar = const Value.absent(),
                required int revision,
                required String job,
                required int number,
                required String element,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => AnnotationGroupsCompanion.insert(
                workspaceId: workspaceId,
                staff: staff,
                bar: bar,
                revision: revision,
                job: job,
                number: number,
                element: element,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnnotationGroupsTable, AnnotationGroup>(table),
                  $$AnnotationGroupsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$AnnotationGroupsTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$AnnotationGroupsTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AnnotationGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $AnnotationGroupsTable,
      AnnotationGroup,
      $$AnnotationGroupsTableFilterComposer,
      $$AnnotationGroupsTableOrderingComposer,
      $$AnnotationGroupsTableAnnotationComposer,
      $$AnnotationGroupsTableCreateCompanionBuilder,
      $$AnnotationGroupsTableUpdateCompanionBuilder,
      (AnnotationGroup, $$AnnotationGroupsTableReferences),
      AnnotationGroup,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$StylesTableCreateCompanionBuilder = StylesCompanion Function({
  required String job,
  required int number,
  required String element,
  required String payload,
  required String workspaceId,
  Value<int> rowid,
});
typedef $$StylesTableUpdateCompanionBuilder = StylesCompanion Function({
  Value<String> job,
  Value<int> number,
  Value<String> element,
  Value<String> payload,
  Value<String> workspaceId,
  Value<int> rowid,
});

final class $$StylesTableReferences
    extends BaseReferences<_$WorkspaceDatabase, $StylesTable, Style> {
  $$StylesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) =>
      db.projects.createAlias('styles__workspace_id__projects__workspace_id');

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StylesTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $StylesTable> {
  $$StylesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StylesTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $StylesTable> {
  $$StylesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StylesTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $StylesTable> {
  $$StylesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get job =>
      $composableBuilder(column: $table.job, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get element =>
      $composableBuilder(column: $table.element, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StylesTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $StylesTable,
          Style,
          $$StylesTableFilterComposer,
          $$StylesTableOrderingComposer,
          $$StylesTableAnnotationComposer,
          $$StylesTableCreateCompanionBuilder,
          $$StylesTableUpdateCompanionBuilder,
          (Style, $$StylesTableReferences),
          Style,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$StylesTableTableManager(_$WorkspaceDatabase db, $StylesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StylesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StylesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StylesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> job = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> element = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> workspaceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StylesCompanion(
                job: job,
                number: number,
                element: element,
                payload: payload,
                workspaceId: workspaceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String job,
                required int number,
                required String element,
                required String payload,
                required String workspaceId,
                Value<int> rowid = const Value.absent(),
              }) => StylesCompanion.insert(
                job: job,
                number: number,
                element: element,
                payload: payload,
                workspaceId: workspaceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StylesTable, Style>(table),
                  $$StylesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$StylesTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$StylesTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$StylesTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $StylesTable,
      Style,
      $$StylesTableFilterComposer,
      $$StylesTableOrderingComposer,
      $$StylesTableAnnotationComposer,
      $$StylesTableCreateCompanionBuilder,
      $$StylesTableUpdateCompanionBuilder,
      (Style, $$StylesTableReferences),
      Style,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$ProjectSettingsTableCreateCompanionBuilder =
    ProjectSettingsCompanion Function({
      required String workspaceId,
      required String palette,
      Value<int> rowid,
    });
typedef $$ProjectSettingsTableUpdateCompanionBuilder =
    ProjectSettingsCompanion Function({
      Value<String> workspaceId,
      Value<String> palette,
      Value<int> rowid,
    });

final class $$ProjectSettingsTableReferences
    extends
        BaseReferences<
          _$WorkspaceDatabase,
          $ProjectSettingsTable,
          ProjectSetting
        > {
  $$ProjectSettingsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) => db.projects
      .createAlias('project_settings__workspace_id__projects__workspace_id');

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProjectSettingsTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $ProjectSettingsTable> {
  $$ProjectSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get palette => $composableBuilder(
    column: $table.palette,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProjectSettingsTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $ProjectSettingsTable> {
  $$ProjectSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get palette => $composableBuilder(
    column: $table.palette,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProjectSettingsTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $ProjectSettingsTable> {
  $$ProjectSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get palette =>
      $composableBuilder(column: $table.palette, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProjectSettingsTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $ProjectSettingsTable,
          ProjectSetting,
          $$ProjectSettingsTableFilterComposer,
          $$ProjectSettingsTableOrderingComposer,
          $$ProjectSettingsTableAnnotationComposer,
          $$ProjectSettingsTableCreateCompanionBuilder,
          $$ProjectSettingsTableUpdateCompanionBuilder,
          (ProjectSetting, $$ProjectSettingsTableReferences),
          ProjectSetting,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$ProjectSettingsTableTableManager(
    _$WorkspaceDatabase db,
    $ProjectSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<String> palette = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectSettingsCompanion(
                workspaceId: workspaceId,
                palette: palette,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                required String palette,
                Value<int> rowid = const Value.absent(),
              }) => ProjectSettingsCompanion.insert(
                workspaceId: workspaceId,
                palette: palette,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProjectSettingsTable, ProjectSetting>(table),
                  $$ProjectSettingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$ProjectSettingsTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$ProjectSettingsTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ProjectSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $ProjectSettingsTable,
      ProjectSetting,
      $$ProjectSettingsTableFilterComposer,
      $$ProjectSettingsTableOrderingComposer,
      $$ProjectSettingsTableAnnotationComposer,
      $$ProjectSettingsTableCreateCompanionBuilder,
      $$ProjectSettingsTableUpdateCompanionBuilder,
      (ProjectSetting, $$ProjectSettingsTableReferences),
      ProjectSetting,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$PageMasksTableCreateCompanionBuilder = PageMasksCompanion Function({
  required String workspaceId,
  required String job,
  required int number,
  required int pixelsWide,
  required int pixelsHigh,
  required double sx,
  required double sy,
  required Uint8List compressed,
  Value<int> rowid,
});
typedef $$PageMasksTableUpdateCompanionBuilder = PageMasksCompanion Function({
  Value<String> workspaceId,
  Value<String> job,
  Value<int> number,
  Value<int> pixelsWide,
  Value<int> pixelsHigh,
  Value<double> sx,
  Value<double> sy,
  Value<Uint8List> compressed,
  Value<int> rowid,
});

final class $$PageMasksTableReferences
    extends BaseReferences<_$WorkspaceDatabase, $PageMasksTable, PageMask> {
  $$PageMasksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) => db.projects
      .createAlias('page_masks__workspace_id__projects__workspace_id');

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PageMasksTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $PageMasksTable> {
  $$PageMasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pixelsWide => $composableBuilder(
    column: $table.pixelsWide,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pixelsHigh => $composableBuilder(
    column: $table.pixelsHigh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sx => $composableBuilder(
    column: $table.sx,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sy => $composableBuilder(
    column: $table.sy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get compressed => $composableBuilder(
    column: $table.compressed,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PageMasksTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $PageMasksTable> {
  $$PageMasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pixelsWide => $composableBuilder(
    column: $table.pixelsWide,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pixelsHigh => $composableBuilder(
    column: $table.pixelsHigh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sx => $composableBuilder(
    column: $table.sx,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sy => $composableBuilder(
    column: $table.sy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get compressed => $composableBuilder(
    column: $table.compressed,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PageMasksTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $PageMasksTable> {
  $$PageMasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get job =>
      $composableBuilder(column: $table.job, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<int> get pixelsWide => $composableBuilder(
    column: $table.pixelsWide,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pixelsHigh => $composableBuilder(
    column: $table.pixelsHigh,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sx =>
      $composableBuilder(column: $table.sx, builder: (column) => column);

  GeneratedColumn<double> get sy =>
      $composableBuilder(column: $table.sy, builder: (column) => column);

  GeneratedColumn<Uint8List> get compressed => $composableBuilder(
    column: $table.compressed,
    builder: (column) => column,
  );

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PageMasksTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $PageMasksTable,
          PageMask,
          $$PageMasksTableFilterComposer,
          $$PageMasksTableOrderingComposer,
          $$PageMasksTableAnnotationComposer,
          $$PageMasksTableCreateCompanionBuilder,
          $$PageMasksTableUpdateCompanionBuilder,
          (PageMask, $$PageMasksTableReferences),
          PageMask,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$PageMasksTableTableManager(_$WorkspaceDatabase db, $PageMasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PageMasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PageMasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PageMasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<String> job = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<int> pixelsWide = const Value.absent(),
                Value<int> pixelsHigh = const Value.absent(),
                Value<double> sx = const Value.absent(),
                Value<double> sy = const Value.absent(),
                Value<Uint8List> compressed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PageMasksCompanion(
                workspaceId: workspaceId,
                job: job,
                number: number,
                pixelsWide: pixelsWide,
                pixelsHigh: pixelsHigh,
                sx: sx,
                sy: sy,
                compressed: compressed,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                required String job,
                required int number,
                required int pixelsWide,
                required int pixelsHigh,
                required double sx,
                required double sy,
                required Uint8List compressed,
                Value<int> rowid = const Value.absent(),
              }) => PageMasksCompanion.insert(
                workspaceId: workspaceId,
                job: job,
                number: number,
                pixelsWide: pixelsWide,
                pixelsHigh: pixelsHigh,
                sx: sx,
                sy: sy,
                compressed: compressed,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PageMasksTable, PageMask>(table),
                  $$PageMasksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$PageMasksTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$PageMasksTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PageMasksTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $PageMasksTable,
      PageMask,
      $$PageMasksTableFilterComposer,
      $$PageMasksTableOrderingComposer,
      $$PageMasksTableAnnotationComposer,
      $$PageMasksTableCreateCompanionBuilder,
      $$PageMasksTableUpdateCompanionBuilder,
      (PageMask, $$PageMasksTableReferences),
      PageMask,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$EditLayersTableCreateCompanionBuilder = EditLayersCompanion Function({
  required String workspaceId,
  required int number,
  required String element,
  required String payload,
  Value<int> rowid,
});
typedef $$EditLayersTableUpdateCompanionBuilder = EditLayersCompanion Function({
  Value<String> workspaceId,
  Value<int> number,
  Value<String> element,
  Value<String> payload,
  Value<int> rowid,
});

final class $$EditLayersTableReferences
    extends BaseReferences<_$WorkspaceDatabase, $EditLayersTable, EditLayer> {
  $$EditLayersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) => db.projects
      .createAlias('edit_layers__workspace_id__projects__workspace_id');

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EditLayersTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $EditLayersTable> {
  $$EditLayersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EditLayersTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $EditLayersTable> {
  $$EditLayersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EditLayersTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $EditLayersTable> {
  $$EditLayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get element =>
      $composableBuilder(column: $table.element, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EditLayersTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $EditLayersTable,
          EditLayer,
          $$EditLayersTableFilterComposer,
          $$EditLayersTableOrderingComposer,
          $$EditLayersTableAnnotationComposer,
          $$EditLayersTableCreateCompanionBuilder,
          $$EditLayersTableUpdateCompanionBuilder,
          (EditLayer, $$EditLayersTableReferences),
          EditLayer,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$EditLayersTableTableManager(_$WorkspaceDatabase db, $EditLayersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EditLayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EditLayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EditLayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> element = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EditLayersCompanion(
                workspaceId: workspaceId,
                number: number,
                element: element,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                required int number,
                required String element,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => EditLayersCompanion.insert(
                workspaceId: workspaceId,
                number: number,
                element: element,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EditLayersTable, EditLayer>(table),
                  $$EditLayersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$EditLayersTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$EditLayersTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EditLayersTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $EditLayersTable,
      EditLayer,
      $$EditLayersTableFilterComposer,
      $$EditLayersTableOrderingComposer,
      $$EditLayersTableAnnotationComposer,
      $$EditLayersTableCreateCompanionBuilder,
      $$EditLayersTableUpdateCompanionBuilder,
      (EditLayer, $$EditLayersTableReferences),
      EditLayer,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$PendingEditsTableCreateCompanionBuilder =
    PendingEditsCompanion Function({
      required int number,
      required String element,
      required String payload,
      required String workspaceId,
      Value<int> rowid,
    });
typedef $$PendingEditsTableUpdateCompanionBuilder =
    PendingEditsCompanion Function({
      Value<int> number,
      Value<String> element,
      Value<String> payload,
      Value<String> workspaceId,
      Value<int> rowid,
    });

final class $$PendingEditsTableReferences
    extends
        BaseReferences<_$WorkspaceDatabase, $PendingEditsTable, PendingEdit> {
  $$PendingEditsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) => db.projects
      .createAlias('pending_edits__workspace_id__projects__workspace_id');

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PendingEditsTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $PendingEditsTable> {
  $$PendingEditsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PendingEditsTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $PendingEditsTable> {
  $$PendingEditsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get element => $composableBuilder(
    column: $table.element,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PendingEditsTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $PendingEditsTable> {
  $$PendingEditsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get element =>
      $composableBuilder(column: $table.element, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PendingEditsTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $PendingEditsTable,
          PendingEdit,
          $$PendingEditsTableFilterComposer,
          $$PendingEditsTableOrderingComposer,
          $$PendingEditsTableAnnotationComposer,
          $$PendingEditsTableCreateCompanionBuilder,
          $$PendingEditsTableUpdateCompanionBuilder,
          (PendingEdit, $$PendingEditsTableReferences),
          PendingEdit,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$PendingEditsTableTableManager(
    _$WorkspaceDatabase db,
    $PendingEditsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingEditsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingEditsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingEditsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> number = const Value.absent(),
                Value<String> element = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> workspaceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingEditsCompanion(
                number: number,
                element: element,
                payload: payload,
                workspaceId: workspaceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int number,
                required String element,
                required String payload,
                required String workspaceId,
                Value<int> rowid = const Value.absent(),
              }) => PendingEditsCompanion.insert(
                number: number,
                element: element,
                payload: payload,
                workspaceId: workspaceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingEditsTable, PendingEdit>(table),
                  $$PendingEditsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$PendingEditsTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$PendingEditsTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PendingEditsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $PendingEditsTable,
      PendingEdit,
      $$PendingEditsTableFilterComposer,
      $$PendingEditsTableOrderingComposer,
      $$PendingEditsTableAnnotationComposer,
      $$PendingEditsTableCreateCompanionBuilder,
      $$PendingEditsTableUpdateCompanionBuilder,
      (PendingEdit, $$PendingEditsTableReferences),
      PendingEdit,
      PrefetchHooks Function({bool workspaceId})
    >;
typedef $$ArchiveLinksTableCreateCompanionBuilder =
    ArchiveLinksCompanion Function({
      required String workspaceId,
      Value<String?> original,
      Value<String?> target,
      Value<String?> fingerprint,
      Value<String?> pending,
      Value<String?> expected,
      Value<int> rowid,
    });
typedef $$ArchiveLinksTableUpdateCompanionBuilder =
    ArchiveLinksCompanion Function({
      Value<String> workspaceId,
      Value<String?> original,
      Value<String?> target,
      Value<String?> fingerprint,
      Value<String?> pending,
      Value<String?> expected,
      Value<int> rowid,
    });

final class $$ArchiveLinksTableReferences
    extends
        BaseReferences<_$WorkspaceDatabase, $ArchiveLinksTable, ArchiveLink> {
  $$ArchiveLinksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _workspaceIdTable(_$WorkspaceDatabase db) => db.projects
      .createAlias('archive_links__workspace_id__projects__workspace_id');

  $$ProjectsTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.workspaceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ArchiveLinksTableFilterComposer
    extends Composer<_$WorkspaceDatabase, $ArchiveLinksTable> {
  $$ArchiveLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get original => $composableBuilder(
    column: $table.original,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pending => $composableBuilder(
    column: $table.pending,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expected => $composableBuilder(
    column: $table.expected,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get workspaceId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ArchiveLinksTableOrderingComposer
    extends Composer<_$WorkspaceDatabase, $ArchiveLinksTable> {
  $$ArchiveLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get original => $composableBuilder(
    column: $table.original,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pending => $composableBuilder(
    column: $table.pending,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expected => $composableBuilder(
    column: $table.expected,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get workspaceId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ArchiveLinksTableAnnotationComposer
    extends Composer<_$WorkspaceDatabase, $ArchiveLinksTable> {
  $$ArchiveLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get original =>
      $composableBuilder(column: $table.original, builder: (column) => column);

  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pending =>
      $composableBuilder(column: $table.pending, builder: (column) => column);

  GeneratedColumn<String> get expected =>
      $composableBuilder(column: $table.expected, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get workspaceId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ArchiveLinksTableTableManager
    extends
        RootTableManager<
          _$WorkspaceDatabase,
          $ArchiveLinksTable,
          ArchiveLink,
          $$ArchiveLinksTableFilterComposer,
          $$ArchiveLinksTableOrderingComposer,
          $$ArchiveLinksTableAnnotationComposer,
          $$ArchiveLinksTableCreateCompanionBuilder,
          $$ArchiveLinksTableUpdateCompanionBuilder,
          (ArchiveLink, $$ArchiveLinksTableReferences),
          ArchiveLink,
          PrefetchHooks Function({bool workspaceId})
        > {
  $$ArchiveLinksTableTableManager(
    _$WorkspaceDatabase db,
    $ArchiveLinksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArchiveLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ArchiveLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ArchiveLinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<String?> original = const Value.absent(),
                Value<String?> target = const Value.absent(),
                Value<String?> fingerprint = const Value.absent(),
                Value<String?> pending = const Value.absent(),
                Value<String?> expected = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArchiveLinksCompanion(
                workspaceId: workspaceId,
                original: original,
                target: target,
                fingerprint: fingerprint,
                pending: pending,
                expected: expected,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                Value<String?> original = const Value.absent(),
                Value<String?> target = const Value.absent(),
                Value<String?> fingerprint = const Value.absent(),
                Value<String?> pending = const Value.absent(),
                Value<String?> expected = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArchiveLinksCompanion.insert(
                workspaceId: workspaceId,
                original: original,
                target: target,
                fingerprint: fingerprint,
                pending: pending,
                expected: expected,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ArchiveLinksTable, ArchiveLink>(table),
                  $$ArchiveLinksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workspaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workspaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workspaceId,
                        referencedTable: $$ArchiveLinksTableReferences
                            ._workspaceIdTable(db),
                        referencedColumn: $$ArchiveLinksTableReferences
                            ._workspaceIdTable(db)
                            .workspaceId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ArchiveLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkspaceDatabase,
      $ArchiveLinksTable,
      ArchiveLink,
      $$ArchiveLinksTableFilterComposer,
      $$ArchiveLinksTableOrderingComposer,
      $$ArchiveLinksTableAnnotationComposer,
      $$ArchiveLinksTableCreateCompanionBuilder,
      $$ArchiveLinksTableUpdateCompanionBuilder,
      (ArchiveLink, $$ArchiveLinksTableReferences),
      ArchiveLink,
      PrefetchHooks Function({bool workspaceId})
    >;

class $WorkspaceDatabaseManager {
  final _$WorkspaceDatabase _db;
  $WorkspaceDatabaseManager(this._db);
  $$ProjectsTableTableManager get projects =>
      $$ProjectsTableTableManager(_db, _db.projects);
  $$PagesTableTableManager get pages =>
      $$PagesTableTableManager(_db, _db.pages);
  $$RecognitionSettingsTableTableManager get recognitionSettings =>
      $$RecognitionSettingsTableTableManager(_db, _db.recognitionSettings);
  $$RecognitionJobsTableTableManager get recognitionJobs =>
      $$RecognitionJobsTableTableManager(_db, _db.recognitionJobs);
  $$RecognitionPagesTableTableManager get recognitionPages =>
      $$RecognitionPagesTableTableManager(_db, _db.recognitionPages);
  $$PagePublicationsTableTableManager get pagePublications =>
      $$PagePublicationsTableTableManager(_db, _db.pagePublications);
  $$RecognitionCacheTableTableManager get recognitionCache =>
      $$RecognitionCacheTableTableManager(_db, _db.recognitionCache);
  $$RecognitionFontTrialsTableTableManager get recognitionFontTrials =>
      $$RecognitionFontTrialsTableTableManager(_db, _db.recognitionFontTrials);
  $$SystemsTableTableManager get systems =>
      $$SystemsTableTableManager(_db, _db.systems);
  $$StavesTableTableManager get staves =>
      $$StavesTableTableManager(_db, _db.staves);
  $$MeasuresTableTableManager get measures =>
      $$MeasuresTableTableManager(_db, _db.measures);
  $$ChordsTableTableManager get chords =>
      $$ChordsTableTableManager(_db, _db.chords);
  $$NotesTableTableManager get notes =>
      $$NotesTableTableManager(_db, _db.notes);
  $$ContextEventsTableTableManager get contextEvents =>
      $$ContextEventsTableTableManager(_db, _db.contextEvents);
  $$CorrectionsTableTableManager get corrections =>
      $$CorrectionsTableTableManager(_db, _db.corrections);
  $$ReviewIssuesTableTableManager get reviewIssues =>
      $$ReviewIssuesTableTableManager(_db, _db.reviewIssues);
  $$AnnotationsTableTableManager get annotations =>
      $$AnnotationsTableTableManager(_db, _db.annotations);
  $$AnnotationGroupsTableTableManager get annotationGroups =>
      $$AnnotationGroupsTableTableManager(_db, _db.annotationGroups);
  $$StylesTableTableManager get styles =>
      $$StylesTableTableManager(_db, _db.styles);
  $$ProjectSettingsTableTableManager get projectSettings =>
      $$ProjectSettingsTableTableManager(_db, _db.projectSettings);
  $$PageMasksTableTableManager get pageMasks =>
      $$PageMasksTableTableManager(_db, _db.pageMasks);
  $$EditLayersTableTableManager get editLayers =>
      $$EditLayersTableTableManager(_db, _db.editLayers);
  $$PendingEditsTableTableManager get pendingEdits =>
      $$PendingEditsTableTableManager(_db, _db.pendingEdits);
  $$ArchiveLinksTableTableManager get archiveLinks =>
      $$ArchiveLinksTableTableManager(_db, _db.archiveLinks);
}
