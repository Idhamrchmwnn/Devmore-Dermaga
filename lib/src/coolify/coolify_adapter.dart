import 'dart:convert';

import 'package:http/http.dart' as http;

import '../platform/platform_adapter.dart';
import 'coolify_client.dart';

/// Needs a token with the `read` and `deploy` permissions. Only [getLogs] also
/// needs `read:sensitive`.
///
/// Permissions: https://coolify.io/docs/api/permissions
class CoolifyAdapter implements PlatformAdapter {
  CoolifyAdapter({
    required Uri baseUrl,
    required String token,
    http.Client Function() createClient = http.Client.new,
    Duration timeout = const Duration(seconds: 15),
  }) : _client = CoolifyClient(
         baseUrl: baseUrl,
         token: token,
         createClient: createClient,
         timeout: timeout,
       );

  final CoolifyClient _client;

  @override
  Future<List<PlatformApp>> listApps() async =>
      switch (await _send('GET', ['applications'])) {
        final List<Object?> apps => [for (final app in apps) _readApp(app)],
        _ => throw _unexpected,
      };

  @override
  Future<AppStatus> getStatus(String appId) async =>
      switch (await _send('GET', ['applications', appId])) {
        final Map<String, Object?> app => _readAppStatus(app['status']),
        _ => throw _unexpected,
      };

  @override
  Future<String> deploy(String appId) async {
    final body = await _send('POST', ['deploy'], query: {'uuid': appId});
    return switch (body) {
      {'deployments': [{'deployment_uuid': final String id}, ...]} => id,
      // Coolify answers 200 even when it refuses to deploy.
      {'deployments': [{'message': final String message}, ...]} =>
        throw PlatformException(
          PlatformFailure.rejected,
          serverMessage: message,
        ),
      _ => throw _unexpected,
    };
  }

  @override
  Future<String> restart(String appId) async =>
      switch (await _send('POST', ['applications', appId, 'restart'])) {
        {'deployment_uuid': final String id} => id,
        _ => throw _unexpected,
      };

  @override
  Future<List<Deployment>> listDeployments(
    String appId, {
    int skip = 0,
    int take = 20,
  }) async {
    final body = await _send(
      'GET',
      ['deployments', 'applications', appId],
      query: {'skip': '$skip', 'take': '$take'},
    );
    return switch (body) {
      {'deployments': final List<Object?> deployments} => [
        for (final deployment in deployments) _readDeployment(deployment),
      ],
      _ => throw _unexpected,
    };
  }

  @override
  Future<String> getLogs(String appId, {int lines = 100}) async {
    final body = await _send(
      'GET',
      ['applications', appId, 'logs'],
      query: {'lines': '$lines'},
    );
    return switch (body) {
      {'logs': final String logs} => logs,
      _ => throw _unexpected,
    };
  }

  static const _unexpected = PlatformException(
    PlatformFailure.unexpectedResponse,
  );

  Future<Object?> _send(
    String method,
    List<String> path, {
    Map<String, String>? query,
  }) async {
    final body = await _client.send(method, path, query: query);
    try {
      return jsonDecode(body);
    } on FormatException {
      throw _unexpected;
    }
  }

  PlatformApp _readApp(Object? json) => switch (json) {
    {'uuid': final String id, 'name': final String name} => PlatformApp(
      id: id,
      name: name,
      status: _readAppStatus(json['status']),
    ),
    _ => throw _unexpected,
  };

  /// Reads `running:healthy`, the older `running (healthy)`, and the
  /// `:excluded` ending of apps that Coolify does not monitor.
  AppStatus _readAppStatus(Object? json) {
    if (json is! String) return const AppStatus(AppState.unknown);
    final parts = json.split(RegExp('[^a-z]+'));
    final state = switch (parts.first) {
      'running' => AppState.running,
      'starting' || 'created' => AppState.starting,
      'restarting' => AppState.restarting,
      'degraded' => AppState.degraded,
      'paused' => AppState.paused,
      'exited' => AppState.stopped,
      _ => AppState.unknown,
    };
    final health = switch (parts.elementAtOrNull(1)) {
      'healthy' => AppHealth.healthy,
      'unhealthy' => AppHealth.unhealthy,
      'starting' => AppHealth.starting,
      _ => AppHealth.unknown,
    };
    return AppStatus(state, health);
  }

  Deployment _readDeployment(Object? json) => switch (json) {
    {'deployment_uuid': final String id} => Deployment(
      id: id,
      status: switch (json['status']) {
        'queued' => DeploymentStatus.queued,
        'in_progress' => DeploymentStatus.inProgress,
        'finished' => DeploymentStatus.finished,
        'failed' => DeploymentStatus.failed,
        'cancelled-by-user' => DeploymentStatus.cancelled,
        'skipped' => DeploymentStatus.skipped,
        _ => DeploymentStatus.unknown,
      },
      createdAt: _readTime(json['created_at']),
      isRestart: json['restart_only'] == true,
      isRollback: json['rollback'] == true,
      // Coolify uses 0 for a deployment of the app itself.
      pullRequestId: switch (json['pull_request_id']) {
        final int id when id > 0 => id,
        _ => null,
      },
      // Coolify keeps "HEAD" until it has resolved the commit.
      commit: switch (json['commit']) {
        'HEAD' => null,
        final commit => _readText(commit),
      },
      commitMessage: _readText(json['commit_message']),
    ),
    _ => throw _unexpected,
  };

  /// Coolify stores times in UTC, so a time without a zone is UTC too.
  DateTime? _readTime(Object? json) {
    if (json is! String) return null;
    final time = DateTime.tryParse(json);
    if (time == null || time.isUtc) return time;
    return DateTime.tryParse('${json}Z');
  }

  String? _readText(Object? json) => json is String ? json : null;
}
