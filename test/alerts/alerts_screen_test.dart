import 'package:dermaga/src/alerts/alert_store.dart';
import 'package:dermaga/src/servers/server.dart';
import 'package:dermaga/src/servers/server_repository.dart';
import 'package:dermaga/src/storage/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_alerts.dart';
import '../support/fake_token_vault.dart';
import '../support/memory_database.dart';
import '../support/pump_app.dart';

void main() {
  late AppDatabase database;
  late FakeAlertNotifier notifier;
  late FakeAlertSchedule schedule;

  setUp(() {
    database = memoryDatabase();
    notifier = FakeAlertNotifier();
    schedule = FakeAlertSchedule();
  });

  Future<Server> addServer({String url = 'https://example.com'}) =>
      ServerRepository(database, FakeTokenVault()).add(
        name: 'Home lab',
        baseUrl: Uri.parse(url),
        platform: ServerPlatform.coolify,
        token: 'fake-token',
      );

  Future<void> openAlerts(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    String tooltip = 'Failed deployment alerts',
  }) async {
    await pumpApp(
      tester,
      locale: locale,
      database: database,
      alertNotifier: notifier,
      alertSchedule: schedule,
    );
    await tester.tap(find.byTooltip(tooltip));
    await tester.pumpAndSettle();
  }

  Future<void> toggle(WidgetTester tester) async {
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
  }

  bool isOn(WidgetTester tester) =>
      tester.widget<Switch>(find.byType(Switch)).value;

  testWidgets('is off until the user turns it on', (tester) async {
    await openAlerts(tester);

    expect(isOn(tester), isFalse);
    expect(notifier.permissionRequests, 0);
    expect(find.textContaining('every 15 minutes'), findsOneWidget);
  });

  testWidgets('starts after the permission and forgets old checks', (
    tester,
  ) async {
    final server = await addServer();
    final store = AlertStore(database);
    await store.saveCompleted(server.id, DateTime(2026));
    await openAlerts(tester);

    await toggle(tester);

    expect(isOn(tester), isTrue);
    expect(notifier.permissionRequests, 1);
    expect(schedule.active, isTrue);
    expect(await store.checks(), isEmpty);
    expect(find.text('Not fully checked yet'), findsOneWidget);
  });

  testWidgets('stays off without the permission and says how to allow it', (
    tester,
  ) async {
    notifier
      ..allowed = false
      ..answer = false;
    await openAlerts(tester);

    await toggle(tester);

    expect(isOn(tester), isFalse);
    expect(schedule.active, isFalse);
    expect(find.textContaining('Android blocks'), findsOneWidget);
    await tester.tap(find.text('Open notification settings'));
    expect(notifier.settingsOpened, 1);
  });

  testWidgets('turns off', (tester) async {
    schedule.active = true;
    await openAlerts(tester);
    expect(isOn(tester), isTrue);

    await toggle(tester);

    expect(isOn(tester), isFalse);
    expect(schedule.active, isFalse);
  });

  testWidgets('notices a permission that was taken away', (tester) async {
    schedule.active = true;
    await openAlerts(tester);
    expect(find.textContaining('Android blocks'), findsNothing);

    notifier.allowed = false;
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.textContaining('Android blocks'), findsOneWidget);
  });

  testWidgets('says so when the change does not work', (tester) async {
    schedule.startError = StateError('plugin');
    await openAlerts(tester);

    await toggle(tester);

    expect(isOn(tester), isFalse);
    expect(
      find.text('Could not change the alerts. Try again.'),
      findsOneWidget,
    );
  });

  testWidgets('shows when a server was last checked and that it failed', (
    tester,
  ) async {
    final server = await addServer();
    final store = AlertStore(database);
    await store.saveCompleted(server.id, DateTime(2026, 1, 2, 15, 4));
    await store.saveFailed(server.id);
    schedule.active = true;
    await openAlerts(tester);

    expect(find.textContaining('Jan 2, 2026, 3:04 PM'), findsOneWidget);
    expect(find.textContaining('The latest check failed'), findsOneWidget);
  });

  testWidgets('warns about servers that use HTTP', (tester) async {
    await addServer(url: 'http://192.168.1.10:8000');
    await openAlerts(tester);

    expect(find.textContaining('without encryption'), findsOneWidget);
  });

  testWidgets('does not warn about HTTPS servers', (tester) async {
    await addServer();
    await openAlerts(tester);

    expect(find.textContaining('without encryption'), findsNothing);
  });

  testWidgets('fits a small screen with large text in Indonesian', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await addServer(url: 'http://192.168.1.10:8000');
    schedule.active = true;
    notifier.allowed = false;

    await openAlerts(
      tester,
      locale: const Locale('id'),
      tooltip: 'Peringatan deployment gagal',
    );

    expect(tester.takeException(), isNull);
  });
}
