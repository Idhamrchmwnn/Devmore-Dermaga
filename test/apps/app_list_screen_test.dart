import 'dart:async';

import 'package:dermaga/src/platform/platform_adapter.dart';
import 'package:dermaga/src/servers/server.dart';
import 'package:dermaga/src/servers/server_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_platform_adapter.dart';
import '../support/fake_token_vault.dart';
import '../support/memory_database.dart';
import '../support/pump_app.dart';

void main() {
  late FakeTokenVault vault;
  late FakePlatformAdapter adapter;

  setUp(() {
    vault = FakeTokenVault();
    adapter = FakePlatformAdapter()
      ..apps = const [
        PlatformApp(
          id: 'app1',
          name: 'toko-contoh',
          status: AppStatus(AppState.running, AppHealth.healthy),
        ),
      ];
  });

  Future<void> openServer(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    final database = memoryDatabase();
    await ServerRepository(database, vault).add(
      name: 'Home lab',
      baseUrl: Uri.parse('http://192.168.1.10:8000'),
      platform: ServerPlatform.coolify,
      token: '1|fake-token',
    );
    await pumpApp(
      tester,
      locale: locale,
      database: database,
      vault: vault,
      adapter: adapter,
    );
    await tester.tap(find.text('Home lab'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('shows the apps of the tapped server', (tester) async {
    await openServer(tester);

    expect(find.widgetWithText(AppBar, 'Home lab'), findsOneWidget);
    expect(find.text('toko-contoh'), findsOneWidget);
    expect(find.text('Running · Healthy'), findsOneWidget);
  });

  testWidgets('shows the status in Indonesian', (tester) async {
    await openServer(tester, locale: const Locale('id'));

    expect(find.text('Berjalan · Sehat'), findsOneWidget);
  });

  testWidgets('shows progress while the server has not answered', (
    tester,
  ) async {
    adapter.gate = Completer();
    await openServer(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('No apps found'), findsNothing);

    adapter.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('toko-contoh'), findsOneWidget);
  });

  testWidgets('says so when the server has no apps', (tester) async {
    adapter.apps = [];
    await openServer(tester);

    expect(find.text('No apps found'), findsOneWidget);
  });

  testWidgets('explains a failure and can try again', (tester) async {
    adapter.listError = const PlatformException(PlatformFailure.unreachable);
    await openServer(tester);

    expect(find.text('Could not load the apps'), findsOneWidget);
    expect(find.textContaining('could not be reached'), findsOneWidget);

    adapter
      ..listError = null
      ..gate = Completer();
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    adapter.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('toko-contoh'), findsOneWidget);
  });

  testWidgets('explains a token that cannot be read', (tester) async {
    vault.readError = StateError('keystore');
    await openServer(tester);

    expect(find.textContaining('token'), findsOneWidget);
    expect(adapter.listCalls, 0);
  });

  testWidgets('updates the status when pulled down', (tester) async {
    await openServer(tester);
    adapter.apps = const [
      PlatformApp(
        id: 'app1',
        name: 'toko-contoh',
        status: AppStatus(AppState.stopped),
      ),
    ];

    await tester.fling(find.text('toko-contoh'), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();

    expect(find.text('Stopped'), findsOneWidget);
    expect(find.text('Running · Healthy'), findsNothing);
  });

  testWidgets('says the status is old when an update fails', (tester) async {
    await openServer(tester);
    adapter.listError = const PlatformException(PlatformFailure.timedOut);

    await tester.tap(find.byTooltip('Refresh'));
    await tester.pumpAndSettle();

    expect(find.text('toko-contoh'), findsOneWidget);
    expect(find.textContaining('may be out of date'), findsOneWidget);
    expect(find.textContaining('took too long'), findsOneWidget);

    adapter.listError = null;
    await tester.tap(find.byTooltip('Refresh'));
    await tester.pumpAndSettle();
    expect(find.textContaining('may be out of date'), findsNothing);
  });

  testWidgets('survives a failure after pulling down', (tester) async {
    await openServer(tester);
    adapter.listError = const PlatformException(PlatformFailure.serverError);

    await tester.fling(find.text('toko-contoh'), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('may be out of date'), findsOneWidget);
  });

  testWidgets('updates the status when the user returns to Dermaga', (
    tester,
  ) async {
    await openServer(tester);
    expect(adapter.listCalls, 1);

    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();

    expect(adapter.listCalls, 2);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openServer(tester);
    adapter.listError = const PlatformException(PlatformFailure.unreachable);

    await tester.tap(find.byTooltip('Refresh'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
