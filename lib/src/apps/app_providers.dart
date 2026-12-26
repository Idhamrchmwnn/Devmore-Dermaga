import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../coolify/coolify_adapter.dart';
import '../platform/platform_adapter.dart';
import '../servers/server.dart';
import '../servers/server_providers.dart';
import '../servers/server_repository.dart';

typedef PlatformAdapterFactory = PlatformAdapter Function(
  Server server,
  String token,
);

/// The token of a server is not on this phone, so nothing can be requested.
class MissingTokenException implements Exception {
  const MissingTokenException();
}

final platformAdapterFactoryProvider = Provider<PlatformAdapterFactory>(
  (ref) =>
      (server, token) => switch (server.platform) {
        ServerPlatform.coolify => CoolifyAdapter(
          baseUrl: server.baseUrl,
          token: token,
        ),
      },
);

/// Turns a saved server into something that can be asked.
class ServerConnector {
  const ServerConnector(this._repository, this._createAdapter);

  final ServerRepository _repository;
  final PlatformAdapterFactory _createAdapter;

  /// Reads the token again every time, so no copy of it stays in memory.
  Future<PlatformAdapter> connect(Server server) async {
    final token = await _repository.readToken(server.id);
    if (token == null) throw const MissingTokenException();
    return _createAdapter(server, token);
  }
}

final serverConnectorProvider = Provider<ServerConnector>(
  (ref) => ServerConnector(
    ref.watch(serverRepositoryProvider),
    ref.watch(platformAdapterFactoryProvider),
  ),
);

/// The apps on a server, sorted by name.
final appsProvider = FutureProvider.autoDispose
    .family<List<PlatformApp>, Server>(
      (ref, server) async {
        final adapter = await ref
            .watch(serverConnectorProvider)
            .connect(server);
        final apps = await adapter.listApps();
        return [...apps]..sort(_byName);
      },
      // The user decides when to try again. Repeating a rejected token could
      // also get this phone blocked.
      retry: (_, _) => null,
    );

typedef AppKey = ({Server server, String appId});

/// The current status of one app.
final appStatusProvider = FutureProvider.autoDispose.family<AppStatus, AppKey>(
  (ref, key) async {
    final adapter = await ref
        .watch(serverConnectorProvider)
        .connect(key.server);
    return adapter.getStatus(key.appId);
  },
  // For the same reasons as in [appsProvider].
  retry: (_, _) => null,
);

int _byName(PlatformApp a, PlatformApp b) {
  final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
  return byName != 0 ? byName : a.id.compareTo(b.id);
}
