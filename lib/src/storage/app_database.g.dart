// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ServersTable extends Servers with TableInfo<$ServersTable, ServerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _baseUrlMeta = const VerificationMeta(
    'baseUrl',
  );
  @override
  late final GeneratedColumn<String> baseUrl = GeneratedColumn<String>(
    'base_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ServerPlatform, String> platform =
      GeneratedColumn<String>(
        'platform',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ServerPlatform>($ServersTable.$converterplatform);
  @override
  List<GeneratedColumn> get $columns => [id, name, baseUrl, platform];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'servers';
  @override
  VerificationContext validateIntegrity(
    Insertable<ServerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('base_url')) {
      context.handle(
        _baseUrlMeta,
        baseUrl.isAcceptableOrUnknown(data['base_url']!, _baseUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_baseUrlMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ServerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      baseUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_url'],
      )!,
      platform: $ServersTable.$converterplatform.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}platform'],
        )!,
      ),
    );
  }

  @override
  $ServersTable createAlias(String alias) {
    return $ServersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ServerPlatform, String, String> $converterplatform =
      const EnumNameConverter<ServerPlatform>(ServerPlatform.values);
}

class ServerRow extends DataClass implements Insertable<ServerRow> {
  final String id;
  final String name;
  final String baseUrl;
  final ServerPlatform platform;
  const ServerRow({
    required this.id,
    required this.name,
    required this.baseUrl,
    required this.platform,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['base_url'] = Variable<String>(baseUrl);
    {
      map['platform'] = Variable<String>(
        $ServersTable.$converterplatform.toSql(platform),
      );
    }
    return map;
  }

  ServersCompanion toCompanion(bool nullToAbsent) {
    return ServersCompanion(
      id: Value(id),
      name: Value(name),
      baseUrl: Value(baseUrl),
      platform: Value(platform),
    );
  }

  factory ServerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServerRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      baseUrl: serializer.fromJson<String>(json['baseUrl']),
      platform: $ServersTable.$converterplatform.fromJson(
        serializer.fromJson<String>(json['platform']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'baseUrl': serializer.toJson<String>(baseUrl),
      'platform': serializer.toJson<String>(
        $ServersTable.$converterplatform.toJson(platform),
      ),
    };
  }

  ServerRow copyWith({
    String? id,
    String? name,
    String? baseUrl,
    ServerPlatform? platform,
  }) => ServerRow(
    id: id ?? this.id,
    name: name ?? this.name,
    baseUrl: baseUrl ?? this.baseUrl,
    platform: platform ?? this.platform,
  );
  ServerRow copyWithCompanion(ServersCompanion data) {
    return ServerRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      baseUrl: data.baseUrl.present ? data.baseUrl.value : this.baseUrl,
      platform: data.platform.present ? data.platform.value : this.platform,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServerRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('platform: $platform')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, baseUrl, platform);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServerRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.baseUrl == this.baseUrl &&
          other.platform == this.platform);
}

class ServersCompanion extends UpdateCompanion<ServerRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> baseUrl;
  final Value<ServerPlatform> platform;
  final Value<int> rowid;
  const ServersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.baseUrl = const Value.absent(),
    this.platform = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ServersCompanion.insert({
    required String id,
    required String name,
    required String baseUrl,
    required ServerPlatform platform,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       baseUrl = Value(baseUrl),
       platform = Value(platform);
  static Insertable<ServerRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? baseUrl,
    Expression<String>? platform,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (baseUrl != null) 'base_url': baseUrl,
      if (platform != null) 'platform': platform,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ServersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? baseUrl,
    Value<ServerPlatform>? platform,
    Value<int>? rowid,
  }) {
    return ServersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      baseUrl: baseUrl ?? this.baseUrl,
      platform: platform ?? this.platform,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (baseUrl.present) {
      map['base_url'] = Variable<String>(baseUrl.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(
        $ServersTable.$converterplatform.toSql(platform.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('platform: $platform, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ServerChecksTable extends ServerChecks
    with TableInfo<$ServerChecksTable, ServerCheckRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServerChecksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _failedMeta = const VerificationMeta('failed');
  @override
  late final GeneratedColumn<bool> failed = GeneratedColumn<bool>(
    'failed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("failed" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [serverId, completedAt, failed];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'server_checks';
  @override
  VerificationContext validateIntegrity(
    Insertable<ServerCheckRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    } else if (isInserting) {
      context.missing(_serverIdMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('failed')) {
      context.handle(
        _failedMeta,
        failed.isAcceptableOrUnknown(data['failed']!, _failedMeta),
      );
    } else if (isInserting) {
      context.missing(_failedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {serverId};
  @override
  ServerCheckRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServerCheckRow(
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      failed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}failed'],
      )!,
    );
  }

  @override
  $ServerChecksTable createAlias(String alias) {
    return $ServerChecksTable(attachedDatabase, alias);
  }
}

class ServerCheckRow extends DataClass implements Insertable<ServerCheckRow> {
  final String serverId;

  /// The last time every app on the server could be checked.
  final DateTime? completedAt;

  /// Whether the latest check failed, even if only for one app.
  final bool failed;
  const ServerCheckRow({
    required this.serverId,
    this.completedAt,
    required this.failed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['server_id'] = Variable<String>(serverId);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['failed'] = Variable<bool>(failed);
    return map;
  }

  ServerChecksCompanion toCompanion(bool nullToAbsent) {
    return ServerChecksCompanion(
      serverId: Value(serverId),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      failed: Value(failed),
    );
  }

  factory ServerCheckRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServerCheckRow(
      serverId: serializer.fromJson<String>(json['serverId']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      failed: serializer.fromJson<bool>(json['failed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'serverId': serializer.toJson<String>(serverId),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'failed': serializer.toJson<bool>(failed),
    };
  }

  ServerCheckRow copyWith({
    String? serverId,
    Value<DateTime?> completedAt = const Value.absent(),
    bool? failed,
  }) => ServerCheckRow(
    serverId: serverId ?? this.serverId,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    failed: failed ?? this.failed,
  );
  ServerCheckRow copyWithCompanion(ServerChecksCompanion data) {
    return ServerCheckRow(
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      failed: data.failed.present ? data.failed.value : this.failed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServerCheckRow(')
          ..write('serverId: $serverId, ')
          ..write('completedAt: $completedAt, ')
          ..write('failed: $failed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(serverId, completedAt, failed);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServerCheckRow &&
          other.serverId == this.serverId &&
          other.completedAt == this.completedAt &&
          other.failed == this.failed);
}

class ServerChecksCompanion extends UpdateCompanion<ServerCheckRow> {
  final Value<String> serverId;
  final Value<DateTime?> completedAt;
  final Value<bool> failed;
  final Value<int> rowid;
  const ServerChecksCompanion({
    this.serverId = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.failed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ServerChecksCompanion.insert({
    required String serverId,
    this.completedAt = const Value.absent(),
    required bool failed,
    this.rowid = const Value.absent(),
  }) : serverId = Value(serverId),
       failed = Value(failed);
  static Insertable<ServerCheckRow> custom({
    Expression<String>? serverId,
    Expression<DateTime>? completedAt,
    Expression<bool>? failed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (serverId != null) 'server_id': serverId,
      if (completedAt != null) 'completed_at': completedAt,
      if (failed != null) 'failed': failed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ServerChecksCompanion copyWith({
    Value<String>? serverId,
    Value<DateTime?>? completedAt,
    Value<bool>? failed,
    Value<int>? rowid,
  }) {
    return ServerChecksCompanion(
      serverId: serverId ?? this.serverId,
      completedAt: completedAt ?? this.completedAt,
      failed: failed ?? this.failed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (failed.present) {
      map['failed'] = Variable<bool>(failed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServerChecksCompanion(')
          ..write('serverId: $serverId, ')
          ..write('completedAt: $completedAt, ')
          ..write('failed: $failed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppChecksTable extends AppChecks
    with TableInfo<$AppChecksTable, AppCheckRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppChecksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appIdMeta = const VerificationMeta('appId');
  @override
  late final GeneratedColumn<String> appId = GeneratedColumn<String>(
    'app_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Set<String>, String>
  failedDeploymentIds = GeneratedColumn<String>(
    'failed_deployment_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Set<String>>($AppChecksTable.$converterfailedDeploymentIds);
  @override
  List<GeneratedColumn> get $columns => [serverId, appId, failedDeploymentIds];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_checks';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppCheckRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    } else if (isInserting) {
      context.missing(_serverIdMeta);
    }
    if (data.containsKey('app_id')) {
      context.handle(
        _appIdMeta,
        appId.isAcceptableOrUnknown(data['app_id']!, _appIdMeta),
      );
    } else if (isInserting) {
      context.missing(_appIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {serverId, appId};
  @override
  AppCheckRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppCheckRow(
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      )!,
      appId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_id'],
      )!,
      failedDeploymentIds: $AppChecksTable.$converterfailedDeploymentIds
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}failed_deployment_ids'],
            )!,
          ),
    );
  }

  @override
  $AppChecksTable createAlias(String alias) {
    return $AppChecksTable(attachedDatabase, alias);
  }

  static TypeConverter<Set<String>, String> $converterfailedDeploymentIds =
      const _IdSetConverter();
}

class AppCheckRow extends DataClass implements Insertable<AppCheckRow> {
  final String serverId;
  final String appId;
  final Set<String> failedDeploymentIds;
  const AppCheckRow({
    required this.serverId,
    required this.appId,
    required this.failedDeploymentIds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['server_id'] = Variable<String>(serverId);
    map['app_id'] = Variable<String>(appId);
    {
      map['failed_deployment_ids'] = Variable<String>(
        $AppChecksTable.$converterfailedDeploymentIds.toSql(
          failedDeploymentIds,
        ),
      );
    }
    return map;
  }

  AppChecksCompanion toCompanion(bool nullToAbsent) {
    return AppChecksCompanion(
      serverId: Value(serverId),
      appId: Value(appId),
      failedDeploymentIds: Value(failedDeploymentIds),
    );
  }

  factory AppCheckRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppCheckRow(
      serverId: serializer.fromJson<String>(json['serverId']),
      appId: serializer.fromJson<String>(json['appId']),
      failedDeploymentIds: serializer.fromJson<Set<String>>(
        json['failedDeploymentIds'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'serverId': serializer.toJson<String>(serverId),
      'appId': serializer.toJson<String>(appId),
      'failedDeploymentIds': serializer.toJson<Set<String>>(
        failedDeploymentIds,
      ),
    };
  }

  AppCheckRow copyWith({
    String? serverId,
    String? appId,
    Set<String>? failedDeploymentIds,
  }) => AppCheckRow(
    serverId: serverId ?? this.serverId,
    appId: appId ?? this.appId,
    failedDeploymentIds: failedDeploymentIds ?? this.failedDeploymentIds,
  );
  AppCheckRow copyWithCompanion(AppChecksCompanion data) {
    return AppCheckRow(
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      appId: data.appId.present ? data.appId.value : this.appId,
      failedDeploymentIds: data.failedDeploymentIds.present
          ? data.failedDeploymentIds.value
          : this.failedDeploymentIds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppCheckRow(')
          ..write('serverId: $serverId, ')
          ..write('appId: $appId, ')
          ..write('failedDeploymentIds: $failedDeploymentIds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(serverId, appId, failedDeploymentIds);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppCheckRow &&
          other.serverId == this.serverId &&
          other.appId == this.appId &&
          other.failedDeploymentIds == this.failedDeploymentIds);
}

class AppChecksCompanion extends UpdateCompanion<AppCheckRow> {
  final Value<String> serverId;
  final Value<String> appId;
  final Value<Set<String>> failedDeploymentIds;
  final Value<int> rowid;
  const AppChecksCompanion({
    this.serverId = const Value.absent(),
    this.appId = const Value.absent(),
    this.failedDeploymentIds = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppChecksCompanion.insert({
    required String serverId,
    required String appId,
    required Set<String> failedDeploymentIds,
    this.rowid = const Value.absent(),
  }) : serverId = Value(serverId),
       appId = Value(appId),
       failedDeploymentIds = Value(failedDeploymentIds);
  static Insertable<AppCheckRow> custom({
    Expression<String>? serverId,
    Expression<String>? appId,
    Expression<String>? failedDeploymentIds,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (serverId != null) 'server_id': serverId,
      if (appId != null) 'app_id': appId,
      if (failedDeploymentIds != null)
        'failed_deployment_ids': failedDeploymentIds,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppChecksCompanion copyWith({
    Value<String>? serverId,
    Value<String>? appId,
    Value<Set<String>>? failedDeploymentIds,
    Value<int>? rowid,
  }) {
    return AppChecksCompanion(
      serverId: serverId ?? this.serverId,
      appId: appId ?? this.appId,
      failedDeploymentIds: failedDeploymentIds ?? this.failedDeploymentIds,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (appId.present) {
      map['app_id'] = Variable<String>(appId.value);
    }
    if (failedDeploymentIds.present) {
      map['failed_deployment_ids'] = Variable<String>(
        $AppChecksTable.$converterfailedDeploymentIds.toSql(
          failedDeploymentIds.value,
        ),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppChecksCompanion(')
          ..write('serverId: $serverId, ')
          ..write('appId: $appId, ')
          ..write('failedDeploymentIds: $failedDeploymentIds, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ServersTable servers = $ServersTable(this);
  late final $ServerChecksTable serverChecks = $ServerChecksTable(this);
  late final $AppChecksTable appChecks = $AppChecksTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    servers,
    serverChecks,
    appChecks,
  ];
}

typedef $$ServersTableCreateCompanionBuilder = ServersCompanion Function({
  required String id,
  required String name,
  required String baseUrl,
  required ServerPlatform platform,
  Value<int> rowid,
});
typedef $$ServersTableUpdateCompanionBuilder = ServersCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> baseUrl,
  Value<ServerPlatform> platform,
  Value<int> rowid,
});

class $$ServersTableFilterComposer
    extends Composer<_$AppDatabase, $ServersTable> {
  $$ServersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseUrl => $composableBuilder(
    column: $table.baseUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ServerPlatform, ServerPlatform, String>
  get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$ServersTableOrderingComposer
    extends Composer<_$AppDatabase, $ServersTable> {
  $$ServersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseUrl => $composableBuilder(
    column: $table.baseUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ServersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServersTable> {
  $$ServersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get baseUrl =>
      $composableBuilder(column: $table.baseUrl, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ServerPlatform, String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => column);
}

class $$ServersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ServersTable,
          ServerRow,
          $$ServersTableFilterComposer,
          $$ServersTableOrderingComposer,
          $$ServersTableAnnotationComposer,
          $$ServersTableCreateCompanionBuilder,
          $$ServersTableUpdateCompanionBuilder,
          (ServerRow, BaseReferences<_$AppDatabase, $ServersTable, ServerRow>),
          ServerRow,
          PrefetchHooks Function()
        > {
  $$ServersTableTableManager(_$AppDatabase db, $ServersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> baseUrl = const Value.absent(),
                Value<ServerPlatform> platform = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServersCompanion(
                id: id,
                name: name,
                baseUrl: baseUrl,
                platform: platform,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String baseUrl,
                required ServerPlatform platform,
                Value<int> rowid = const Value.absent(),
              }) => ServersCompanion.insert(
                id: id,
                name: name,
                baseUrl: baseUrl,
                platform: platform,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ServersTable, ServerRow>(table),
                  BaseReferences<_$AppDatabase, $ServersTable, ServerRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ServersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ServersTable,
      ServerRow,
      $$ServersTableFilterComposer,
      $$ServersTableOrderingComposer,
      $$ServersTableAnnotationComposer,
      $$ServersTableCreateCompanionBuilder,
      $$ServersTableUpdateCompanionBuilder,
      (ServerRow, BaseReferences<_$AppDatabase, $ServersTable, ServerRow>),
      ServerRow,
      PrefetchHooks Function()
    >;
typedef $$ServerChecksTableCreateCompanionBuilder =
    ServerChecksCompanion Function({
      required String serverId,
      Value<DateTime?> completedAt,
      required bool failed,
      Value<int> rowid,
    });
typedef $$ServerChecksTableUpdateCompanionBuilder =
    ServerChecksCompanion Function({
      Value<String> serverId,
      Value<DateTime?> completedAt,
      Value<bool> failed,
      Value<int> rowid,
    });

class $$ServerChecksTableFilterComposer
    extends Composer<_$AppDatabase, $ServerChecksTable> {
  $$ServerChecksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get failed => $composableBuilder(
    column: $table.failed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ServerChecksTableOrderingComposer
    extends Composer<_$AppDatabase, $ServerChecksTable> {
  $$ServerChecksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get failed => $composableBuilder(
    column: $table.failed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ServerChecksTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServerChecksTable> {
  $$ServerChecksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get failed =>
      $composableBuilder(column: $table.failed, builder: (column) => column);
}

class $$ServerChecksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ServerChecksTable,
          ServerCheckRow,
          $$ServerChecksTableFilterComposer,
          $$ServerChecksTableOrderingComposer,
          $$ServerChecksTableAnnotationComposer,
          $$ServerChecksTableCreateCompanionBuilder,
          $$ServerChecksTableUpdateCompanionBuilder,
          (
            ServerCheckRow,
            BaseReferences<_$AppDatabase, $ServerChecksTable, ServerCheckRow>,
          ),
          ServerCheckRow,
          PrefetchHooks Function()
        > {
  $$ServerChecksTableTableManager(_$AppDatabase db, $ServerChecksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServerChecksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServerChecksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServerChecksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> serverId = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<bool> failed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServerChecksCompanion(
                serverId: serverId,
                completedAt: completedAt,
                failed: failed,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String serverId,
                Value<DateTime?> completedAt = const Value.absent(),
                required bool failed,
                Value<int> rowid = const Value.absent(),
              }) => ServerChecksCompanion.insert(
                serverId: serverId,
                completedAt: completedAt,
                failed: failed,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ServerChecksTable, ServerCheckRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ServerChecksTable,
                    ServerCheckRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ServerChecksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ServerChecksTable,
      ServerCheckRow,
      $$ServerChecksTableFilterComposer,
      $$ServerChecksTableOrderingComposer,
      $$ServerChecksTableAnnotationComposer,
      $$ServerChecksTableCreateCompanionBuilder,
      $$ServerChecksTableUpdateCompanionBuilder,
      (
        ServerCheckRow,
        BaseReferences<_$AppDatabase, $ServerChecksTable, ServerCheckRow>,
      ),
      ServerCheckRow,
      PrefetchHooks Function()
    >;
typedef $$AppChecksTableCreateCompanionBuilder = AppChecksCompanion Function({
  required String serverId,
  required String appId,
  required Set<String> failedDeploymentIds,
  Value<int> rowid,
});
typedef $$AppChecksTableUpdateCompanionBuilder = AppChecksCompanion Function({
  Value<String> serverId,
  Value<String> appId,
  Value<Set<String>> failedDeploymentIds,
  Value<int> rowid,
});

class $$AppChecksTableFilterComposer
    extends Composer<_$AppDatabase, $AppChecksTable> {
  $$AppChecksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appId => $composableBuilder(
    column: $table.appId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Set<String>, Set<String>, String>
  get failedDeploymentIds => $composableBuilder(
    column: $table.failedDeploymentIds,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$AppChecksTableOrderingComposer
    extends Composer<_$AppDatabase, $AppChecksTable> {
  $$AppChecksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appId => $composableBuilder(
    column: $table.appId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get failedDeploymentIds => $composableBuilder(
    column: $table.failedDeploymentIds,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppChecksTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppChecksTable> {
  $$AppChecksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get appId =>
      $composableBuilder(column: $table.appId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Set<String>, String>
  get failedDeploymentIds => $composableBuilder(
    column: $table.failedDeploymentIds,
    builder: (column) => column,
  );
}

class $$AppChecksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppChecksTable,
          AppCheckRow,
          $$AppChecksTableFilterComposer,
          $$AppChecksTableOrderingComposer,
          $$AppChecksTableAnnotationComposer,
          $$AppChecksTableCreateCompanionBuilder,
          $$AppChecksTableUpdateCompanionBuilder,
          (
            AppCheckRow,
            BaseReferences<_$AppDatabase, $AppChecksTable, AppCheckRow>,
          ),
          AppCheckRow,
          PrefetchHooks Function()
        > {
  $$AppChecksTableTableManager(_$AppDatabase db, $AppChecksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppChecksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppChecksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppChecksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> serverId = const Value.absent(),
                Value<String> appId = const Value.absent(),
                Value<Set<String>> failedDeploymentIds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppChecksCompanion(
                serverId: serverId,
                appId: appId,
                failedDeploymentIds: failedDeploymentIds,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String serverId,
                required String appId,
                required Set<String> failedDeploymentIds,
                Value<int> rowid = const Value.absent(),
              }) => AppChecksCompanion.insert(
                serverId: serverId,
                appId: appId,
                failedDeploymentIds: failedDeploymentIds,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppChecksTable, AppCheckRow>(table),
                  BaseReferences<_$AppDatabase, $AppChecksTable, AppCheckRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppChecksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppChecksTable,
      AppCheckRow,
      $$AppChecksTableFilterComposer,
      $$AppChecksTableOrderingComposer,
      $$AppChecksTableAnnotationComposer,
      $$AppChecksTableCreateCompanionBuilder,
      $$AppChecksTableUpdateCompanionBuilder,
      (
        AppCheckRow,
        BaseReferences<_$AppDatabase, $AppChecksTable, AppCheckRow>,
      ),
      AppCheckRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ServersTableTableManager get servers =>
      $$ServersTableTableManager(_db, _db.servers);
  $$ServerChecksTableTableManager get serverChecks =>
      $$ServerChecksTableTableManager(_db, _db.serverChecks);
  $$AppChecksTableTableManager get appChecks =>
      $$AppChecksTableTableManager(_db, _db.appChecks);
}
