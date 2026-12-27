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
  late FakePlatformAdapter adapter;

  setUp(() {
    adapter = FakePlatformAdapter()
      ..logs = 'baris 1\nbaris 2'
      ..apps = const [
        PlatformApp(
          id: 'app1',
          name: 'toko-contoh',
          status: AppStatus(AppState.running, AppHealth.healthy),
        ),
      ];
  });

  Future<void> openRow(WidgetTester tester) async {
    final row = find.widgetWithIcon(ListTile, Icons.article_outlined);
    // On a small screen the row does not exist until it is scrolled to.
    await tester.scrollUntilVisible(
      row,
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
  }

  /// Opens the explanation that comes before the logs.
  Future<void> openLogs(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    String address = 'https://coolify.example.com',
  }) async {
    final database = memoryDatabase();
    final vault = FakeTokenVault();
    await ServerRepository(database, vault).add(
      name: 'Home lab',
      baseUrl: Uri.parse(address),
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
    await tester.pumpAndSettle();
    await tester.tap(find.text('toko-contoh'));
    await tester.pumpAndSettle();
    await openRow(tester);
  }

  final show = find.text('Show logs');

  Future<void> agree(WidgetTester tester) async {
    await tester.ensureVisible(show);
    await tester.pumpAndSettle();
    await tester.tap(show);
    await tester.pumpAndSettle();
  }

  void returnToDermaga(WidgetTester tester) {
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
  }

  testWidgets('explains the risk and requests nothing before that', (
    tester,
  ) async {
    await openLogs(tester);
    returnToDermaga(tester);
    await tester.pumpAndSettle();

    expect(find.textContaining('read:sensitive'), findsOneWidget);
    expect(find.textContaining('private keys'), findsOneWidget);
    expect(find.textContaining('uses HTTP'), findsNothing);
    expect(adapter.logCalls, isEmpty);
  });

  testWidgets('warns about HTTP', (tester) async {
    await openLogs(tester, address: 'http://192.168.1.10:8000');

    expect(find.textContaining('uses HTTP'), findsOneWidget);
  });

  testWidgets('shows the logs after the user agrees', (tester) async {
    await openLogs(tester);
    await agree(tester);

    expect(adapter.logCalls, [('app1', 200)]);
    expect(find.text('baris 1\nbaris 2'), findsOneWidget);
    expect(find.text('toko-contoh · Home lab'), findsOneWidget);
  });

  testWidgets('works in Indonesian', (tester) async {
    await openLogs(tester, locale: const Locale('id'));

    expect(find.text('Baca log di Dermaga?'), findsOneWidget);
    expect(find.text('Tampilkan log'), findsOneWidget);
  });

  testWidgets('explains once, but loads again on every visit', (tester) async {
    await openLogs(tester);
    await agree(tester);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    adapter.logs = 'baris 3';
    await openRow(tester);

    expect(show, findsNothing);
    expect(find.text('baris 3'), findsOneWidget);
    expect(adapter.logCalls, hasLength(2));
  });

  testWidgets('leaves out terminal colors', (tester) async {
    adapter.logs = '\x1B[1;32mINFO\x1B[0m siap\r\n[2/3] lanjut\n';
    await openLogs(tester);
    await agree(tester);

    expect(find.text('INFO siap\n[2/3] lanjut'), findsOneWidget);
  });

  testWidgets('says so when the app printed nothing', (tester) async {
    adapter.logs = '\n';
    await openLogs(tester);
    await agree(tester);

    expect(find.text('No logs yet'), findsOneWidget);
  });

  testWidgets('says how to add the permission and tries again', (tester) async {
    adapter.logsError = const PlatformException(
      PlatformFailure.missingPermission,
    );
    await openLogs(tester);
    await agree(tester);
    expect(
      find.textContaining('does not have the read:sensitive permission'),
      findsOneWidget,
    );
    expect(find.textContaining('Keys & Tokens'), findsOneWidget);
    // Nothing is repeated without the user.
    expect(adapter.logCalls, hasLength(1));

    adapter.logsError = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('baris 1\nbaris 2'), findsOneWidget);
  });

  testWidgets('says when the app is not running', (tester) async {
    adapter.logsError = const PlatformException(PlatformFailure.appNotRunning);
    await openLogs(tester);
    await agree(tester);

    expect(find.textContaining('is not running'), findsOneWidget);
  });

  testWidgets('keeps the old logs when updating fails', (tester) async {
    await openLogs(tester);
    await agree(tester);
    adapter.logsError = const PlatformException(PlatformFailure.timedOut);
    await tester.tap(find.byTooltip('Refresh'));
    await tester.pumpAndSettle();

    expect(find.text('baris 1\nbaris 2'), findsOneWidget);
    expect(find.textContaining('may be out of date'), findsOneWidget);
  });

  testWidgets('starts at the newest lines', (tester) async {
    adapter.logs = [for (var i = 1; i <= 200; i++) 'baris $i'].join('\n');
    await openLogs(tester);
    await agree(tester);

    final screen =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    final text = tester.getRect(find.byType(SelectableText));
    expect(text.top, lessThan(0));
    expect(text.bottom, lessThanOrEqualTo(screen));
  });

  testWidgets('updates when the user returns to Dermaga', (tester) async {
    await openLogs(tester);
    await agree(tester);
    returnToDermaga(tester);
    await tester.pumpAndSettle();

    expect(adapter.logCalls, hasLength(2));
  });

  testWidgets('can be left while loading', (tester) async {
    adapter.logsGate = Completer<void>();
    await openLogs(tester);
    await tester.tap(show);
    await tester.pump();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    adapter.logsGate!.complete();
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'toko-contoh'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    adapter.logs = 'x' * 500;
    await openLogs(tester, address: 'http://192.168.1.10:8000');
    await agree(tester);

    expect(find.text('x' * 500), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
