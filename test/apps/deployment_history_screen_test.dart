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

  Deployment deployment(
    int number, {
    DeploymentStatus status = DeploymentStatus.finished,
    DateTime? createdAt,
  }) => Deployment(
    id: 'dep$number',
    status: status,
    createdAt: createdAt,
    isRestart: false,
    commitMessage: 'commit $number',
  );

  /// Newest first, like the server.
  List<Deployment> history(int count) => [
    for (var number = count; number > 0; number--) deployment(number),
  ];

  Future<void> openHistory(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    bool settle = true,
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
    await tester.pumpAndSettle();
    await tester.tap(find.text('toko-contoh'));
    await tester.pumpAndSettle();
    final row = find.widgetWithIcon(ListTile, Icons.history);
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }
  }

  final loadMore = find.text('Load older deployments');

  Future<void> scrollToEnd(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      loadMore,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    // The button can exist just below the screen.
    await tester.ensureVisible(loadMore);
    await tester.pumpAndSettle();
  }

  testWidgets('shows the status, commit, and local time', (tester) async {
    final time = DateTime.utc(2026, 12, 22, 10, 15);
    adapter.deployments = [
      deployment(2, status: DeploymentStatus.failed, createdAt: time),
      deployment(1),
    ];
    await openHistory(tester);

    expect(find.text('toko-contoh · Home lab'), findsOneWidget);
    expect(find.text('Failed'), findsOneWidget);
    expect(find.text('commit 2'), findsOneWidget);
    final local = time.toLocal();
    final material = MaterialLocalizations.of(
      tester.element(find.text('Failed')),
    );
    expect(
      find.text(
        '${material.formatShortDate(local)}, '
        '${material.formatTimeOfDay(TimeOfDay.fromDateTime(local))}',
      ),
      findsOneWidget,
    );
    expect(find.text('Unknown time'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('commit 2')).dy,
      lessThan(tester.getTopLeft(find.text('commit 1')).dy),
    );
    expect(loadMore, findsNothing);
  });

  testWidgets('works in Indonesian', (tester) async {
    adapter.deployments = [deployment(1, status: DeploymentStatus.failed)];
    await openHistory(tester, locale: const Locale('id'));

    expect(find.text('Riwayat deployment'), findsOneWidget);
    expect(find.text('Gagal'), findsOneWidget);
  });

  testWidgets('says so when there are no deployments', (tester) async {
    await openHistory(tester);

    expect(find.text('No deployments yet'), findsOneWidget);
  });

  testWidgets('explains a failure and tries again', (tester) async {
    adapter
      ..deployments = history(1)
      ..deploymentsError = const PlatformException(PlatformFailure.notFound);
    await openHistory(tester);
    expect(find.textContaining('not on the server anymore'), findsOneWidget);
    // Nothing is repeated without the user.
    expect(adapter.deploymentSkips, [0]);

    adapter.deploymentsError = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('commit 1'), findsOneWidget);
  });

  testWidgets('keeps the old history when updating fails', (tester) async {
    adapter.deployments = history(1);
    await openHistory(tester);
    adapter.deploymentsError = const PlatformException(
      PlatformFailure.timedOut,
    );
    await tester.tap(find.byTooltip('Refresh'));
    await tester.pumpAndSettle();

    expect(find.text('commit 1'), findsOneWidget);
    expect(find.textContaining('may be out of date'), findsOneWidget);
  });

  testWidgets('loads older deployments without repeating any', (tester) async {
    adapter.deployments = history(25);
    await openHistory(tester);
    // Moves "commit 6", already on the screen, to the second page.
    adapter.deployments = history(26);
    await scrollToEnd(tester);
    await tester.tap(loadMore);
    await tester.pumpAndSettle();

    expect(adapter.deploymentSkips, [0, 20]);
    expect(find.text('commit 6'), findsOneWidget);
    expect(loadMore, findsNothing);
    await tester.scrollUntilVisible(
      find.text('commit 1'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('can try again when older deployments fail to load', (
    tester,
  ) async {
    adapter.deployments = history(25);
    await openHistory(tester);
    await scrollToEnd(tester);
    adapter.deploymentsError = const PlatformException(PlatformFailure.busy);
    await tester.tap(loadMore);
    await tester.pumpAndSettle();
    expect(find.textContaining('too many requests'), findsOneWidget);
    expect(find.text('commit 6'), findsOneWidget);

    adapter.deploymentsError = null;
    await scrollToEnd(tester);
    await tester.tap(loadMore);
    await tester.pumpAndSettle();
    expect(find.textContaining('too many requests'), findsNothing);
    expect(adapter.deploymentSkips, [0, 20, 20]);
  });

  testWidgets('drops an older page that arrives after a refresh', (
    tester,
  ) async {
    adapter.deployments = history(25);
    await openHistory(tester);
    await scrollToEnd(tester);
    final slowPage = adapter.deploymentsGate = Completer<void>();
    await tester.tap(loadMore);
    await tester.pump();

    adapter
      ..deploymentsGate = null
      ..deployments = [deployment(99)];
    await tester.tap(find.byTooltip('Refresh'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    slowPage.complete();
    await tester.pumpAndSettle();

    expect(find.text('commit 99'), findsOneWidget);
    expect(find.text('commit 5'), findsNothing);
  });

  testWidgets('can be left while loading', (tester) async {
    adapter
      ..deployments = history(25)
      ..deploymentsGate = Completer<void>();
    await openHistory(tester, settle: false);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    adapter.deploymentsGate!.complete();
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'toko-contoh'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('can be left while loading older deployments', (tester) async {
    adapter.deployments = history(25);
    await openHistory(tester);
    await scrollToEnd(tester);
    adapter.deploymentsGate = Completer<void>();
    await tester.tap(loadMore);
    await tester.pump();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    adapter.deploymentsGate!.complete();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('updates when the user returns to Dermaga', (tester) async {
    await openHistory(tester);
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

    expect(adapter.deploymentSkips, [0, 0]);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    adapter.deployments = history(25);
    await openHistory(tester);
    await scrollToEnd(tester);

    expect(tester.takeException(), isNull);
  });
}
