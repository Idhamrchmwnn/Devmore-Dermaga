import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../coolify/coolify_adapter.dart';
import '../platform/platform_adapter.dart';
import '../servers/server.dart';
import '../servers/server_providers.dart';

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

/// The apps on a server, sorted by name.
final appsProvider = FutureProvider.autoDispose
    .family<List<PlatformApp>, Server>(
      (ref, server) async {
        final repository = ref.watch(serverRepositoryProvider);
        final createAdapter = ref.watch(platformAdapterFactoryProvider);

        final token = await repository.readToken(server.id);
        if (token == null) throw const MissingTokenException();
        final apps = await createAdapter(server, token).listApps();
        return [...apps]..sort(_byName);
      },
      // The user decides when to try again. Repeating a rejected token could
      // also get this phone blocked.
      retry: (_, _) => null,
    );

int _byName(PlatformApp a, PlatformApp b) {
  final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
  return byName != 0 ? byName : a.id.compareTo(b.id);
}
