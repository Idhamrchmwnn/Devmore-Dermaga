import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../storage/app_database.dart';
import 'server.dart';
import 'token_vault.dart';

/// Keeps the server list and the token vault in step with each other.
class ServerRepository {
  ServerRepository(this._database, this._vault);

  static const _uuid = Uuid();

  final AppDatabase _database;
  final TokenVault _vault;

  Stream<List<Server>> watchAll() {
    final query = _database.select(_database.servers)
      ..orderBy([
        (row) => OrderingTerm(expression: row.name.collate(Collate.noCase)),
        (row) => OrderingTerm(expression: row.id),
      ]);
    return query.watch().map((rows) => rows.map(_toServer).toList());
  }

  Future<String?> readToken(String serverId) => _vault.read(serverId);

  Future<Server> add({
    required String name,
    required Uri baseUrl,
    required ServerPlatform platform,
    required String token,
  }) async {
    if (baseUrl.userInfo.isNotEmpty) {
      // The URL is stored unencrypted. Keep its value out of the error too.
      throw ArgumentError('The server URL must not contain credentials.');
    }

    final server = Server(
      id: _uuid.v4(),
      name: name,
      baseUrl: baseUrl,
      platform: platform,
    );
    await _vault.write(server.id, token);
    try {
      await _database
          .into(_database.servers)
          .insert(
            ServersCompanion.insert(
              id: server.id,
              name: server.name,
              baseUrl: server.baseUrl.toString(),
              platform: server.platform,
            ),
          );
    } catch (_) {
      await _vault.delete(server.id);
      rethrow;
    }
    return server;
  }

  /// Removes the server from this phone only. Nothing changes on the server.
  Future<void> remove(String serverId) async {
    // Token first: if this fails, the server stays listed and can be retried.
    await _vault.delete(serverId);
    await _database.transaction(() async {
      await (_database.delete(
        _database.servers,
      )..where((row) => row.id.equals(serverId))).go();
      await (_database.delete(
        _database.serverChecks,
      )..where((row) => row.serverId.equals(serverId))).go();
      await (_database.delete(
        _database.appChecks,
      )..where((row) => row.serverId.equals(serverId))).go();
    });
  }

  Server _toServer(ServerRow row) => Server(
    id: row.id,
    name: row.name,
    baseUrl: Uri.parse(row.baseUrl),
    platform: row.platform,
  );
}
