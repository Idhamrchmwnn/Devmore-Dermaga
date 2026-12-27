import 'package:dermaga/src/alerts/alert_store.dart';
import 'package:dermaga/src/alerts/deployment_alert_checker.dart';
import 'package:dermaga/src/apps/app_providers.dart';
import 'package:dermaga/src/platform/platform_adapter.dart';
import 'package:dermaga/src/servers/server.dart';
import 'package:dermaga/src/servers/server_repository.dart';
import 'package:dermaga/src/storage/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_alerts.dart';
import '../support/fake_platform_adapter.dart';
import '../support/fake_token_vault.dart';
import '../support/memory_database.dart';

Deployment deployment(
  String id, {
  DeploymentStatus status = DeploymentStatus.failed,
  int? pullRequestId,
}) => Deployment(
  id: id,
  status: status,
  createdAt: null,
  isRestart: false,
  pullRequestId: pullRequestId,
);

PlatformApp app(String id) =>
    PlatformApp(id: id, name: id, status: const AppStatus(AppState.running));

void main() {
  late AppDatabase database;
  late FakeTokenVault vault;
  late ServerRepository servers;
  late AlertStore store;
  late FakeAlertNotifier notifier;
  late Map<String, FakePlatformAdapter> adapters;
  late DeploymentAlertChecker checker;
  final now = DateTime(2026, 1, 2, 3, 4);

  setUp(() {
    database = memoryDatabase();
    vault = FakeTokenVault();
    servers = ServerRepository(database, vault);
    store = AlertStore(database);
    notifier = FakeAlertNotifier();
    adapters = {};
    checker = DeploymentAlertChecker(
      servers: servers,
      connector: ServerConnector(
        servers,
        (server, _) => adapters[server.name]!,
      ),
      store: store,
      notifier: notifier,
      now: () => now,
    );
  });

  tearDown(() => database.close());

  Future<(Server, FakePlatformAdapter)> addServer(String name) async {
    final adapter = adapters[name] = FakePlatformAdapter()..apps = [app('web')];
    final server = await servers.add(
      name: name,
      baseUrl: Uri.parse('https://example.com'),
      platform: ServerPlatform.coolify,
      token: 'fake-token',
    );
    return (server, adapter);
  }

  List<String> shownIds() => [
    for (final failure in notifier.shown) failure.deployment.id,
  ];

  test('stays silent about failures from before the first check', () async {
    final (_, adapter) = await addServer('A');
    adapter.deployments = [deployment('old')];

    await checker.check();
    await checker.check();

    expect(notifier.shown, isEmpty);
  });

  test('reports a new failure once', () async {
    final (server, adapter) = await addServer('A');
    adapter.deployments = [deployment('old')];
    await checker.check();

    adapter.deployments = [deployment('new'), deployment('old')];
    await checker.check();
    await checker.check();

    expect(shownIds(), ['new']);
    expect(notifier.shown.single.server, server);
    expect(notifier.shown.single.app.id, 'web');
  });

  test('reports a known deployment that fails later', () async {
    final (_, adapter) = await addServer('A');
    adapter.deployments = [
      deployment('d1', status: DeploymentStatus.inProgress),
    ];
    await checker.check();

    adapter.deployments = [deployment('d1')];
    await checker.check();

    expect(shownIds(), ['d1']);
  });

  test('ignores deployments that did not fail', () async {
    final (_, adapter) = await addServer('A');
    await checker.check();

    adapter.deployments = [
      for (final status in DeploymentStatus.values)
        if (status != DeploymentStatus.failed)
          deployment(status.name, status: status),
    ];
    await checker.check();

    expect(notifier.shown, isEmpty);
  });

  test(
    'reports only the newest failure of the app and of each preview',
    () async {
      final (_, adapter) = await addServer('A');
      await checker.check();

      adapter.deployments = [
        deployment('app2'),
        deployment('pr7-2', pullRequestId: 7),
        deployment('app1'),
        deployment('pr7-1', pullRequestId: 7),
        deployment('pr8', pullRequestId: 8),
      ];
      await checker.check();

      expect(shownIds(), unorderedEquals(['app2', 'pr7-2', 'pr8']));
    },
  );

  test('reports the first failure of an app added later', () async {
    final (_, adapter) = await addServer('A');
    await checker.check();

    adapter
      ..apps = [app('web'), app('blog')]
      ..deploymentsByApp['blog'] = [deployment('first')];
    await checker.check();

    expect(shownIds(), ['first']);
  });

  test('stays silent about old failures it could not read at first', () async {
    final (_, adapter) = await addServer('A');
    adapter
      ..apps = [app('web'), app('blog')]
      ..deploymentsByApp['blog'] = [deployment('old')]
      ..deploymentsErrorByApp['blog'] = const PlatformException(
        PlatformFailure.unexpectedResponse,
      );
    await checker.check();

    adapter.deploymentsErrorByApp.clear();
    await checker.check();
    expect(notifier.shown, isEmpty);

    adapter.deploymentsByApp['blog'] = [deployment('new'), deployment('old')];
    await checker.check();
    expect(shownIds(), ['new']);
  });

  test('checks the other apps when one of them cannot be read', () async {
    final (server, adapter) = await addServer('A');
    adapter.apps = [app('gone'), app('web')];
    await checker.check();

    adapter
      ..deploymentsErrorByApp['gone'] = const PlatformException(
        PlatformFailure.notFound,
      )
      ..deploymentsByApp['web'] = [deployment('new')];
    await checker.check();

    expect(shownIds(), ['new']);
    expect((await store.checks())[server.id]!.failed, isTrue);
  });

  test('stops asking a server that rejects the token', () async {
    final (_, adapter) = await addServer('A');
    adapter
      ..apps = [app('a'), app('b'), app('c')]
      ..deploymentsError = const PlatformException(
        PlatformFailure.invalidToken,
      );

    await checker.check();

    expect(adapter.deploymentSkips, hasLength(1));
  });

  test('checks the other servers when one of them fails', () async {
    final (broken, brokenAdapter) = await addServer('A');
    final (working, workingAdapter) = await addServer('B');
    await checker.check();

    brokenAdapter.listError = const PlatformException(PlatformFailure.timedOut);
    workingAdapter.deployments = [deployment('new')];
    await checker.check();

    expect(shownIds(), ['new']);
    final checks = await store.checks();
    expect(checks[broken.id]!.failed, isTrue);
    expect(checks[broken.id]!.completedAt, now);
    expect(checks[working.id]!.failed, isFalse);
  });

  test('records a missing token as a failed check', () async {
    final (server, _) = await addServer('A');
    vault.tokens.clear();

    await checker.check();

    final check = (await store.checks())[server.id]!;
    expect(check.failed, isTrue);
    expect(check.completedAt, isNull);
  });

  test('reports a failure again when the notification did not work', () async {
    final (_, adapter) = await addServer('A');
    await checker.check();

    adapter.deployments = [deployment('new')];
    notifier.showError = StateError('plugin');
    await checker.check();
    notifier.showError = null;
    await checker.check();

    expect(shownIds(), ['new']);
  });

  test('sends nothing while Android blocks the notifications', () async {
    final (_, adapter) = await addServer('A');
    await checker.check();
    final calls = adapter.listCalls;

    notifier.allowed = false;
    adapter.deployments = [deployment('new')];
    await checker.check();
    expect(adapter.listCalls, calls);

    notifier.allowed = true;
    await checker.check();
    expect(shownIds(), ['new']);
  });
}
