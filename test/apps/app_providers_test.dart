import 'package:dermaga/src/apps/app_providers.dart';
import 'package:dermaga/src/coolify/coolify_adapter.dart';
import 'package:dermaga/src/platform/platform_adapter.dart';
import 'package:dermaga/src/servers/server.dart';
import 'package:dermaga/src/servers/server_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_platform_adapter.dart';
import '../support/fake_token_vault.dart';
import '../support/memory_database.dart';

void main() {
  final server = Server(
    id: 'server1',
    name: 'Home lab',
    baseUrl: Uri.parse('http://192.168.1.10:8000'),
    platform: ServerPlatform.coolify,
  );
  late FakeTokenVault vault;
  late FakePlatformAdapter adapter;
  late List<(Server, String)> created;

  setUp(() {
    vault = FakeTokenVault()..tokens[server.id] = '1|fake-token';
    adapter = FakePlatformAdapter();
    created = [];
  });

  // Keeps Riverpod's default retry, unlike the widget tests.
  ProviderContainer container() {
    final database = memoryDatabase();
    addTearDown(database.close);
    return ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        tokenVaultProvider.overrideWithValue(vault),
        platformAdapterFactoryProvider.overrideWithValue((server, token) {
          created.add((server, token));
          return adapter;
        }),
      ],
    );
  }

  test('uses the Coolify adapter for a Coolify server', () {
    final create = ProviderContainer.test().read(
      platformAdapterFactoryProvider,
    );

    expect(create(server, '1|fake-token'), isA<CoolifyAdapter>());
  });

  test('asks the server with its own token', () async {
    await container().read(appsProvider(server).future);

    expect(created, [(server, '1|fake-token')]);
  });

  test('sorts apps by name and ignores case', () async {
    PlatformApp app(String id, String name) => PlatformApp(
      id: id,
      name: name,
      status: const AppStatus(AppState.running),
    );
    adapter.apps = [
      app('1', 'toko'),
      app('3', 'Blog'),
      app('2', 'blog'),
      app('4', 'api'),
    ];

    final apps = await container().read(appsProvider(server).future);

    expect(apps.map((app) => app.id), ['4', '2', '3', '1']);
  });

  test('does not contact the server without a token', () async {
    vault.tokens.clear();

    await expectLater(
      container().read(appsProvider(server).future),
      throwsA(isA<MissingTokenException>()),
    );
    expect(created, isEmpty);
  });

  test('does not repeat a failed request by itself', () async {
    adapter.listError = const PlatformException(PlatformFailure.invalidToken);
    final providers = container();
    providers.listen(appsProvider(server), (_, _) {});

    // Riverpod would try again after 200 ms.
    await Future<void>.delayed(const Duration(milliseconds: 500));

    expect(adapter.listCalls, 1);
    expect(providers.read(appsProvider(server)).hasError, isTrue);
  });
}
