import 'package:flutter/foundation.dart';

enum AppState {
  running,
  starting,
  restarting,

  /// Some containers work and others do not.
  degraded,
  paused,
  stopped,
  unknown,
}

enum AppHealth {
  healthy,
  unhealthy,

  /// The health check has not finished yet.
  starting,

  /// There is no health check, or the server did not report one.
  unknown,
}

@immutable
class AppStatus {
  const AppStatus(this.state, [this.health = AppHealth.unknown]);

  final AppState state;
  final AppHealth health;

  @override
  bool operator ==(Object other) =>
      other is AppStatus && other.state == state && other.health == health;

  @override
  int get hashCode => Object.hash(state, health);

  @override
  String toString() => 'AppStatus(${state.name}, ${health.name})';
}

/// An application on a server. Not the Dermaga app itself.
@immutable
class PlatformApp {
  const PlatformApp({
    required this.id,
    required this.name,
    required this.status,
  });

  final String id;
  final String name;
  final AppStatus status;
}

enum DeploymentStatus {
  queued,
  inProgress,
  finished,
  failed,
  cancelled,
  skipped,
  unknown,
}

@immutable
class Deployment {
  const Deployment({
    required this.id,
    required this.status,
    required this.createdAt,
    required this.isRestart,
    this.isRollback = false,
    this.pullRequestId,
    this.commit,
    this.commitMessage,
  });

  final String id;
  final DeploymentStatus status;

  /// In UTC. Null when the server sent no readable time.
  final DateTime? createdAt;

  /// Whether this only restarted the app, without building it again.
  final bool isRestart;

  /// Whether this went back to an earlier version.
  final bool isRollback;

  /// Set when this deployed a preview of a pull request, not the app itself.
  final int? pullRequestId;

  /// Null when the server does not know the exact commit.
  final String? commit;
  final String? commitMessage;
}

enum PlatformFailure {
  invalidToken,
  missingPermission,
  apiDisabled,

  /// The server only accepts API requests from certain IP addresses.
  addressNotAllowed,
  forbidden,
  redirected,
  notFound,

  /// Too many requests, or the deployment queue is full.
  busy,

  /// The server answered, but refused to start the deployment.
  rejected,

  /// Logs are only available while the app has a container.
  appNotRunning,
  unexpectedResponse,
  serverError,
  secureConnectionFailed,
  timedOut,
  unreachable,
}

class PlatformException implements Exception {
  const PlatformException(
    this.failure, {
    this.serverMessage,
    this.redirectTarget,
  });

  final PlatformFailure failure;

  /// The server's own explanation, in the server's language.
  final String? serverMessage;

  /// Set when [failure] is [PlatformFailure.redirected].
  final Uri? redirectTarget;

  @override
  String toString() => 'PlatformException(${failure.name})';
}

/// What Dermaga can do on one server. Every platform implements this.
///
/// All methods throw [PlatformException] when they fail. There is no way to
/// delete anything on a server, on purpose.
abstract interface class PlatformAdapter {
  Future<List<PlatformApp>> listApps();

  Future<AppStatus> getStatus(String appId);

  /// Queues a deployment and returns its id.
  ///
  /// Do not retry automatically after [PlatformFailure.timedOut] or
  /// [PlatformFailure.unreachable]: the server may have accepted the request.
  Future<String> deploy(String appId);

  /// Restarts without building again and returns the id of the deployment that
  /// does it. The warning about retries on [deploy] applies here too.
  Future<String> restart(String appId);

  /// Newest first.
  Future<List<Deployment>> listDeployments(
    String appId, {
    int skip = 0,
    int take = 20,
  });

  /// The last [lines] lines. May contain secrets that the app printed.
  Future<String> getLogs(String appId, {int lines = 100});
}
