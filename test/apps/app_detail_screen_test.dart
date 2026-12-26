import 'dart:async';

import 'package:dermaga/src/auth/device_auth.dart';
import 'package:dermaga/src/platform/platform_adapter.dart';
import 'package:dermaga/src/servers/server.dart';
import 'package:dermaga/src/servers/server_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_device_auth.dart';
import '../support/fake_platform_adapter.dart';
import '../support/fake_token_vault.dart';
import '../support/memory_database.dart';
import '../support/pump_app.dart';

void main() {
  late FakeTokenVault vault;
  late FakePlatformAdapter adapter;
  late FakeDeviceAuth deviceAuth;

  setUp(() {
    vault = FakeTokenVault();
    deviceAuth = FakeDeviceAuth();
    adapter = FakePlatformAdapter()
      ..apps = const [
        PlatformApp(
          id: 'app1',
          name: 'toko-contoh',
          status: AppStatus(AppState.running, AppHealth.healthy),
        ),
      ];
  });

  Future<void> openApp(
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
      deviceAuth: deviceAuth,
    );
    await tester.tap(find.text('Home lab'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('toko-contoh'));
    await tester.pumpAndSettle();
  }

  Finder button(String label) => find.ancestor(
    of: find.text(label),
    matching: find.bySubtype<ButtonStyleButton>(),
  );

  Future<void> tapButton(WidgetTester tester, String label) async {
    await tester.ensureVisible(button(label));
    await tester.tap(button(label));
    await tester.pumpAndSettle();
  }

  /// Taps the button on the screen, then the same word in the dialog.
  Future<void> confirm(WidgetTester tester, String label) async {
    await tapButton(tester, label);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(TextButton, label),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('shows the current status, not the one from the list', (
    tester,
  ) async {
    adapter.status = const AppStatus(AppState.stopped);
    await openApp(tester);

    expect(find.widgetWithText(AppBar, 'toko-contoh'), findsOneWidget);
    expect(find.text('Home lab'), findsOneWidget);
    expect(find.text('Stopped'), findsOneWidget);
  });

  testWidgets('keeps the status from the list when updating fails', (
    tester,
  ) async {
    adapter.statusError = const PlatformException(PlatformFailure.timedOut);
    await openApp(tester);

    expect(find.text('Running · Healthy'), findsOneWidget);
    expect(find.textContaining('may be out of date'), findsOneWidget);

    adapter.statusError = null;
    await tester.tap(find.byTooltip('Refresh'));
    await tester.pumpAndSettle();
    expect(find.textContaining('may be out of date'), findsNothing);
  });

  testWidgets('deploys after the dialog and the screen lock', (tester) async {
    await openApp(tester);
    await tapButton(tester, 'Deploy');

    expect(find.text('Deploy toko-contoh?'), findsOneWidget);
    expect(find.textContaining('Home lab'), findsWidgets);
    expect(deviceAuth.prompts, isEmpty);
    expect(adapter.deployed, isEmpty);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Deploy'),
      ),
    );
    await tester.pumpAndSettle();

    expect(deviceAuth.prompts.single.reason, contains('toko-contoh'));
    expect(deviceAuth.prompts.single.reason, contains('Home lab'));
    expect(adapter.deployed, ['app1']);
    expect(adapter.restarted, isEmpty);
    expect(find.textContaining('Deployment queued'), findsOneWidget);
  });

  testWidgets('restarts after the dialog and the screen lock', (tester) async {
    await openApp(tester);
    await confirm(tester, 'Restart');

    expect(deviceAuth.prompts, hasLength(1));
    expect(adapter.restarted, ['app1']);
    expect(adapter.deployed, isEmpty);
    expect(find.textContaining('Restart queued'), findsOneWidget);
  });

  testWidgets('works in Indonesian', (tester) async {
    await openApp(tester, locale: const Locale('id'));
    await confirm(tester, 'Mulai ulang');

    expect(adapter.restarted, ['app1']);
  });

  testWidgets('sends nothing when the dialog is cancelled', (tester) async {
    await openApp(tester);
    await tapButton(tester, 'Deploy');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(deviceAuth.prompts, isEmpty);
    expect(adapter.deployed, isEmpty);
  });

  for (final (result, text) in [
    (DeviceAuthResult.cancelled, null),
    (DeviceAuthResult.notSetUp, 'Set up a screen lock'),
    (DeviceAuthResult.lockedOut, 'Too many attempts'),
    (DeviceAuthResult.failed, 'could not confirm'),
  ]) {
    testWidgets('sends nothing when the screen lock is ${result.name}', (
      tester,
    ) async {
      deviceAuth.result = result;
      await openApp(tester);
      await confirm(tester, 'Deploy');

      expect(deviceAuth.prompts, hasLength(1));
      expect(adapter.deployed, isEmpty);
      expect(find.textContaining('queued'), findsNothing);
      if (text != null) expect(find.textContaining(text), findsOneWidget);
      expect(
        tester.widget<ButtonStyleButton>(button('Deploy')).enabled,
        isTrue,
      );
    });
  }

  testWidgets('blocks a second action until the server answers', (
    tester,
  ) async {
    adapter.actionGate = Completer();
    await openApp(tester);
    await confirm(tester, 'Deploy');

    for (final label in ['Deploy', 'Restart']) {
      expect(tester.widget<ButtonStyleButton>(button(label)).enabled, isFalse);
    }

    adapter.actionGate!.complete();
    await tester.pumpAndSettle();
    expect(adapter.deployed, ['app1']);
    for (final label in ['Deploy', 'Restart']) {
      expect(tester.widget<ButtonStyleButton>(button(label)).enabled, isTrue);
    }
  });

  testWidgets('does not repeat a deploy that timed out', (tester) async {
    adapter.actionError = const PlatformException(PlatformFailure.timedOut);
    await openApp(tester);
    await confirm(tester, 'Deploy');
    await tester.pump(const Duration(minutes: 1));

    expect(adapter.deployed, ['app1']);
    expect(find.textContaining('may have received'), findsOneWidget);
  });

  testWidgets('replaces the old result when an action starts again', (
    tester,
  ) async {
    adapter.actionError = const PlatformException(PlatformFailure.busy);
    await openApp(tester);
    await confirm(tester, 'Deploy');
    expect(find.textContaining('too many requests'), findsOneWidget);

    adapter.actionError = null;
    await confirm(tester, 'Deploy');
    await tester.pumpAndSettle();

    expect(find.textContaining('too many requests'), findsNothing);
    expect(find.textContaining('Deployment queued'), findsOneWidget);
  });

  testWidgets('explains a token that cannot be read', (tester) async {
    await openApp(tester);
    vault.readError = StateError('keystore');
    await confirm(tester, 'Deploy');

    expect(adapter.deployed, isEmpty);
    expect(find.textContaining('could not be read'), findsWidgets);
  });

  testWidgets('still reports the result after leaving the screen', (
    tester,
  ) async {
    adapter.actionGate = Completer();
    adapter.actionError = const PlatformException(PlatformFailure.busy);
    await openApp(tester);
    await confirm(tester, 'Deploy');
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    adapter.actionGate!.complete();
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.textContaining('toko-contoh'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('updates the list after going back', (tester) async {
    await openApp(tester);
    adapter.apps = const [
      PlatformApp(
        id: 'app1',
        name: 'toko-contoh',
        status: AppStatus(AppState.restarting),
      ),
    ];
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Restarting'), findsOneWidget);
  });

  testWidgets('updates the status when the user returns to Dermaga', (
    tester,
  ) async {
    await openApp(tester);
    final calls = adapter.statusCalls;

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

    expect(adapter.statusCalls, calls + 1);
  });

  testWidgets('shows the result on a small screen with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    adapter
      ..statusError = const PlatformException(PlatformFailure.unreachable)
      ..actionError = const PlatformException(PlatformFailure.unreachable);
    await openApp(tester);
    await tester.scrollUntilVisible(button('Restart'), 100);
    await confirm(tester, 'Restart');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    // The text is taller than the screen, so check that it starts on it.
    expect(
      tester.getTopLeft(find.textContaining('may have received')).dy,
      inInclusiveRange(0, 200),
    );
  });
}
