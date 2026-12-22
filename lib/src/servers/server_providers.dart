import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../coolify/coolify_connection_tester.dart';
import '../storage/app_database.dart';
import 'connection_tester.dart';
import 'server.dart';
import 'server_repository.dart';
import 'token_vault.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase.onDevice();
  ref.onDispose(database.close);
  return database;
});

final tokenVaultProvider = Provider<TokenVault>(
  (ref) => const SecureTokenVault(FlutterSecureStorage()),
);

final serverRepositoryProvider = Provider<ServerRepository>(
  (ref) => ServerRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(tokenVaultProvider),
  ),
);

final connectionTesterProvider = Provider<ConnectionTester>(
  (ref) => const CoolifyConnectionTester(),
);

final serversProvider = StreamProvider<List<Server>>(
  (ref) => ref.watch(serverRepositoryProvider).watchAll(),
);
