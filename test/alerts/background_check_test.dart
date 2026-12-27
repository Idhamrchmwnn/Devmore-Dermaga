import 'package:dermaga/src/alerts/alert_providers.dart';
import 'package:dermaga/src/alerts/background_check.dart';
import 'package:dermaga/src/apps/app_providers.dart';
import 'package:dermaga/src/platform/platform_adapter.dart';
import 'package:dermaga/src/servers/server.dart';
import 'package:dermaga/src/servers/server_providers.dart';
import 'package:dermaga/src/servers/server_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_alerts.dart';
import '../support/fake_platform_adapter.dart';
import '../support/fake_token_vault.dart';
import '../support/memory_database.dart';

void main() {
  test('checks with the real providers and closes the database', () async {
    final database = memoryDatabase();
    final vault = FakeTokenVault();
    final adapter = FakePlatformAdapter()
      ..apps = const [
        PlatformApp(
          id: 'app1',
          name: 'blog',
          status: AppStatus(AppState.running),
        ),
      ];
    await ServerRepository(database, vault).add(
      name: 'Home lab',
      baseUrl: Uri.parse('https://example.com'),
      platform: ServerPlatform.coolify,
      token: 'fake-token',
    );

    await runDeploymentCheck(
      ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          tokenVaultProvider.overrideWithValue(vault),
          alertNotifierProvider.overrideWithValue(FakeAlertNotifier()),
          platformAdapterFactoryProvider.overrideWithValue((_, _) => adapter),
        ],
      ),
    );

    expect(adapter.deploymentSkips, [0]);
    await expectLater(
      database.customSelect('SELECT 1').get(),
      throwsA(anything),
    );
  });

  test('a check that breaks does not throw', () async {
    final database = memoryDatabase();
    await database.customStatement('DROP TABLE servers');

    await runDeploymentCheck(
      ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          alertNotifierProvider.overrideWithValue(FakeAlertNotifier()),
        ],
      ),
    );
  });
}
