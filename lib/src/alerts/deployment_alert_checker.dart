import '../apps/app_providers.dart';
import '../platform/platform_adapter.dart';
import '../servers/server.dart';
import '../servers/server_repository.dart';
import 'alert_notifier.dart';
import 'alert_store.dart';

/// Looks for deployments that failed since the previous check.
///
/// Only reads from the servers. It never deploys or restarts anything.
class DeploymentAlertChecker {
  const DeploymentAlertChecker({
    required this._servers,
    required this._connector,
    required this._store,
    required this._notifier,
    this._now = DateTime.now,
  });

  final ServerRepository _servers;
  final ServerConnector _connector;
  final AlertStore _store;
  final AlertNotifier _notifier;
  final DateTime Function() _now;

  Future<void> check() async {
    // Failures found now would count as known without anyone seeing them.
    if (!await _notifier.isAllowed()) return;

    final checks = await _store.checks();
    for (final server in await _servers.watchAll().first) {
      // Until every app was checked once, an app without saved failures may
      // simply not have been read yet.
      final hasBaseline = checks[server.id]?.completedAt != null;
      bool isComplete;
      try {
        isComplete = await _checkServer(server, hasBaseline: hasBaseline);
      } catch (_) {
        isComplete = false;
      }
      if (isComplete) {
        await _store.saveCompleted(server.id, _now());
      } else {
        await _store.saveFailed(server.id);
      }
    }
  }

  /// Returns whether every app could be checked.
  Future<bool> _checkServer(Server server, {required bool hasBaseline}) async {
    final adapter = await _connector.connect(server);
    var isComplete = true;
    for (final app in await adapter.listApps()) {
      try {
        final deployments = await adapter.listDeployments(app.id);
        await _checkApp(server, app, deployments, hasBaseline: hasBaseline);
      } on PlatformException catch (e) {
        // Anything else goes wrong for the other apps too. Asking again could
        // take long or get this phone blocked.
        if (e.failure != PlatformFailure.notFound &&
            e.failure != PlatformFailure.unexpectedResponse) {
          rethrow;
        }
        isComplete = false;
      }
    }
    return isComplete;
  }

  Future<void> _checkApp(
    Server server,
    PlatformApp app,
    List<Deployment> deployments, {
    required bool hasBaseline,
  }) async {
    final failed = [
      for (final deployment in deployments)
        if (deployment.status == DeploymentStatus.failed) deployment,
    ];
    final known =
        await _store.knownFailures(server.id, app.id) ??
        (hasBaseline ? const <String>{} : null);

    if (known != null) {
      // Newest first, so only the newest failure of each target is shown.
      final targets = <int?>{};
      for (final deployment in failed) {
        if (known.contains(deployment.id)) continue;
        if (!targets.add(deployment.pullRequestId)) continue;
        await _notifier.show(
          DeploymentFailure(server: server, app: app, deployment: deployment),
        );
      }
    }
    // Last, so a notification that did not work is tried again.
    await _store.saveKnownFailures(server.id, app.id, {
      for (final deployment in failed) deployment.id,
    });
  }
}
