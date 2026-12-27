import 'package:drift/drift.dart';

import '../storage/app_database.dart';

/// What the background checks need to remember between two runs.
class AlertStore {
  const AlertStore(this._database);

  final AppDatabase _database;

  /// By server id. Servers that were never checked are missing.
  Future<Map<String, ServerCheckRow>> checks() async => {
    for (final row in await _database.select(_database.serverChecks).get())
      row.serverId: row,
  };

  Future<void> saveCompleted(String serverId, DateTime time) => _database
      .into(_database.serverChecks)
      .insertOnConflictUpdate(
        ServerChecksCompanion.insert(
          serverId: serverId,
          completedAt: Value(time),
          failed: false,
        ),
      );

  /// Keeps the time of the last complete check.
  Future<void> saveFailed(String serverId) => _database
      .into(_database.serverChecks)
      .insertOnConflictUpdate(
        ServerChecksCompanion.insert(serverId: serverId, failed: true),
      );

  /// Null when this app was never checked.
  Future<Set<String>?> knownFailures(String serverId, String appId) async {
    final query = _database.select(_database.appChecks)
      ..where((row) => row.serverId.equals(serverId) & row.appId.equals(appId));
    return (await query.getSingleOrNull())?.failedDeploymentIds;
  }

  Future<void> saveKnownFailures(
    String serverId,
    String appId,
    Set<String> deploymentIds,
  ) => _database
      .into(_database.appChecks)
      .insertOnConflictUpdate(
        AppChecksCompanion.insert(
          serverId: serverId,
          appId: appId,
          failedDeploymentIds: deploymentIds,
        ),
      );

  Future<void> clear() => _database.transaction(() async {
    await _database.delete(_database.serverChecks).go();
    await _database.delete(_database.appChecks).go();
  });
}
