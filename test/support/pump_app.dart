import 'package:dermaga/src/alerts/alert_providers.dart';
import 'package:dermaga/src/app.dart';
import 'package:dermaga/src/apps/app_providers.dart';
import 'package:dermaga/src/auth/device_auth.dart';
import 'package:dermaga/src/servers/server_providers.dart';
import 'package:dermaga/src/storage/app_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_alerts.dart';
import 'fake_connection_tester.dart';
import 'fake_device_auth.dart';
import 'fake_platform_adapter.dart';
import 'fake_token_vault.dart';
import 'memory_database.dart';

Future<void> pumpApp(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  AppDatabase? database,
  FakeTokenVault? vault,
  FakeConnectionTester? connectionTester,
  FakePlatformAdapter? adapter,
  FakeDeviceAuth? deviceAuth,
  FakeAlertNotifier? alertNotifier,
  FakeAlertSchedule? alertSchedule,
}) async {
  final appDatabase = database ?? memoryDatabase();
  addTearDown(appDatabase.close);
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        appDatabaseProvider.overrideWithValue(appDatabase),
        tokenVaultProvider.overrideWithValue(vault ?? FakeTokenVault()),
        connectionTesterProvider.overrideWithValue(
          connectionTester ?? FakeConnectionTester(),
        ),
        platformAdapterFactoryProvider.overrideWithValue(
          (_, _) => adapter ?? FakePlatformAdapter(),
        ),
        deviceAuthProvider.overrideWithValue(deviceAuth ?? FakeDeviceAuth()),
        alertNotifierProvider.overrideWithValue(
          alertNotifier ?? FakeAlertNotifier(),
        ),
        alertScheduleProvider.overrideWithValue(
          alertSchedule ?? FakeAlertSchedule(),
        ),
      ],
      child: const DermagaApp(),
    ),
  );
  await tester.pumpAndSettle();
}
