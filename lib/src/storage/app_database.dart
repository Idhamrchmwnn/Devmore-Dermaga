import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/common.dart';

import '../servers/server.dart';
import 'app_database.steps.dart';

part 'app_database.g.dart';

/// Never add a token column here. Tokens belong in the TokenVault.
@DataClassName('ServerRow')
class Servers extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get baseUrl => text()();
  TextColumn get platform => textEnum<ServerPlatform>()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// How the background checks of a server went.
@DataClassName('ServerCheckRow')
class ServerChecks extends Table {
  TextColumn get serverId => text()();

  /// The last time every app on the server could be checked.
  DateTimeColumn get completedAt => dateTime().nullable()();

  /// Whether the latest check failed, even if only for one app.
  BoolColumn get failed => boolean()();

  @override
  Set<Column<Object>> get primaryKey => {serverId};
}

/// The failed deployments of an app that need no notification anymore.
@DataClassName('AppCheckRow')
class AppChecks extends Table {
  TextColumn get serverId => text()();
  TextColumn get appId => text()();
  TextColumn get failedDeploymentIds => text().map(const _IdSetConverter())();

  @override
  Set<Column<Object>> get primaryKey => {serverId, appId};
}

class _IdSetConverter extends TypeConverter<Set<String>, String> {
  const _IdSetConverter();

  @override
  Set<String> fromSql(String fromDb) => {
    for (final id in jsonDecode(fromDb) as List<Object?>) id! as String,
  };

  @override
  String toSql(Set<String> value) => jsonEncode(value.toList());
}

/// The background check has its own connection. Without this, a write fails at
/// once while the other connection is writing.
void waitForOtherConnections(CommonDatabase database) =>
    database.execute('PRAGMA busy_timeout = 5000');

@DriftDatabase(tables: [Servers, ServerChecks, AppChecks])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.onDevice()
    : super(
        driftDatabase(
          name: 'dermaga',
          native: const DriftNativeOptions(
            databaseDirectory: getApplicationSupportDirectory,
            setup: waitForOtherConnections,
          ),
        ),
      );

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        await m.createTable(schema.serverChecks);
        await m.createTable(schema.appChecks);
      },
    ),
  );
}
