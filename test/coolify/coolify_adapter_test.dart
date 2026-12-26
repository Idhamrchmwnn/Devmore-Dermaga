import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dermaga/src/coolify/coolify_adapter.dart';
import 'package:dermaga/src/platform/platform_adapter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  CoolifyAdapter adapter(MockClientHandler handler) => CoolifyAdapter(
    baseUrl: Uri.parse('http://192.168.1.10:8000'),
    token: '1|fake-token',
    createClient: () => MockClient(handler),
    timeout: const Duration(milliseconds: 50),
  );

  /// Answers every request with [body] and records what was sent.
  (CoolifyAdapter, List<http.Request>) respond(Object? body, [int code = 200]) {
    final sent = <http.Request>[];
    final result = adapter((request) async {
      sent.add(request);
      return http.Response.bytes(utf8.encode(jsonEncode(body)), code);
    });
    return (result, sent);
  }

  Matcher failsWith(PlatformFailure failure, {Object? serverMessage}) =>
      throwsA(
        isA<PlatformException>()
            .having((e) => e.failure, 'failure', failure)
            .having(
              (e) => e.serverMessage,
              'serverMessage',
              serverMessage ?? anything,
            ),
      );

  group('requests', () {
    final calls =
        <String, (Future<Object?> Function(PlatformAdapter), String, String)>{
          'listApps': ((a) => a.listApps(), 'GET', '/api/v1/applications'),
          'getStatus': (
            (a) => a.getStatus('app1'),
            'GET',
            '/api/v1/applications/app1',
          ),
          'deploy': (
            (a) => a.deploy('app1'),
            'POST',
            '/api/v1/deploy?uuid=app1',
          ),
          'restart': (
            (a) => a.restart('app1'),
            'POST',
            '/api/v1/applications/app1/restart',
          ),
          'listDeployments': (
            (a) => a.listDeployments('app1', skip: 20, take: 10),
            'GET',
            '/api/v1/deployments/applications/app1?skip=20&take=10',
          ),
          'getLogs': (
            (a) => a.getLogs('app1', lines: 50),
            'GET',
            '/api/v1/applications/app1/logs?lines=50',
          ),
        };
    calls.forEach((name, call) {
      test('$name sends ${call.$2} ${call.$3}', () async {
        final (coolify, sent) = respond(null, 500);
        await expectLater(
          call.$1(coolify),
          failsWith(PlatformFailure.serverError),
        );

        // One request only: a repeated deploy would queue it twice.
        final request = sent.single;
        expect(request.method, call.$2);
        expect(request.url.toString(), 'http://192.168.1.10:8000${call.$3}');
        expect(request.headers['Authorization'], 'Bearer 1|fake-token');
        expect(request.headers['Accept'], 'application/json');
        expect(request.followRedirects, isFalse);
      });
    });

    test('keep an app id inside its path segment', () async {
      final (coolify, sent) = respond({'status': 'exited'});
      await coolify.getStatus('a/b?c');

      expect(sent.single.url.path, '/api/v1/applications/a%2Fb%3Fc');
      expect(sent.single.url.hasQuery, isFalse);
    });
  });

  group('listApps', () {
    test('reads the id, name, and status', () async {
      final (coolify, _) = respond([
        {
          'uuid': 'app1',
          'name': 'Toko Contoh – uji',
          'status': 'running:healthy',
          'fqdn': null,
        },
        {'uuid': 'app2', 'name': 'blog', 'status': 'exited'},
      ]);
      final apps = await coolify.listApps();

      expect(apps.map((app) => app.id), ['app1', 'app2']);
      expect(apps.map((app) => app.name), ['Toko Contoh – uji', 'blog']);
      expect(apps.map((app) => app.status), const [
        AppStatus(AppState.running, AppHealth.healthy),
        AppStatus(AppState.stopped),
      ]);
    });

    test('accepts a server without apps', () async {
      final (coolify, _) = respond(<Object>[]);

      expect(await coolify.listApps(), isEmpty);
    });

    for (final body in <Object?>[
      null,
      {'data': <Object>[]},
      ['app1'],
      [
        {'name': 'no id'},
      ],
    ]) {
      test('does not accept ${jsonEncode(body)}', () async {
        final (coolify, _) = respond(body);

        await expectLater(
          coolify.listApps(),
          failsWith(PlatformFailure.unexpectedResponse),
        );
      });
    }
  });

  group('getStatus', () {
    final statuses = {
      'running:healthy': const AppStatus(AppState.running, AppHealth.healthy),
      'running:unhealthy': const AppStatus(
        AppState.running,
        AppHealth.unhealthy,
      ),
      'running:starting': const AppStatus(AppState.running, AppHealth.starting),
      'running:unknown': const AppStatus(AppState.running),
      'running:healthy:excluded': const AppStatus(
        AppState.running,
        AppHealth.healthy,
      ),
      'running (healthy)': const AppStatus(AppState.running, AppHealth.healthy),
      'running': const AppStatus(AppState.running),
      'starting:unknown': const AppStatus(AppState.starting),
      'created:unknown': const AppStatus(AppState.starting),
      'restarting:unknown': const AppStatus(AppState.restarting),
      'degraded:unhealthy': const AppStatus(
        AppState.degraded,
        AppHealth.unhealthy,
      ),
      'degraded:excluded': const AppStatus(AppState.degraded),
      'paused:unknown': const AppStatus(AppState.paused),
      'exited': const AppStatus(AppState.stopped),
      'exited:unhealthy': const AppStatus(
        AppState.stopped,
        AppHealth.unhealthy,
      ),
      'something-new': const AppStatus(AppState.unknown),
      null: const AppStatus(AppState.unknown),
    };
    statuses.forEach((text, expected) {
      test('reads $text', () async {
        final (coolify, _) = respond({'uuid': 'app1', 'status': text});

        expect(await coolify.getStatus('app1'), expected);
      });
    });
  });

  group('deploy', () {
    test('returns the id of the queued deployment', () async {
      final (coolify, _) = respond({
        'deployments': [
          {
            'message': 'Application blog deployment queued.',
            'resource_uuid': 'app1',
            'deployment_uuid': 'dep1',
          },
        ],
      });

      expect(await coolify.deploy('app1'), 'dep1');
    });

    test('fails when the server answers 200 without a deployment', () async {
      final (coolify, _) = respond({
        'deployments': [
          {
            'message': 'Unauthorized to deploy this application.',
            'resource_uuid': 'app1',
          },
        ],
      });

      await expectLater(
        coolify.deploy('app1'),
        failsWith(
          PlatformFailure.rejected,
          serverMessage: 'Unauthorized to deploy this application.',
        ),
      );
    });

    test('does not accept a response without deployments', () async {
      final (coolify, _) = respond({'deployments': <Object>[]});

      await expectLater(
        coolify.deploy('app1'),
        failsWith(PlatformFailure.unexpectedResponse),
      );
    });
  });

  group('restart', () {
    test('returns the id of the queued deployment', () async {
      final (coolify, _) = respond({
        'message': 'Restart request queued.',
        'deployment_uuid': 'dep2',
      });

      expect(await coolify.restart('app1'), 'dep2');
    });

    test('does not accept a response without a deployment id', () async {
      final (coolify, _) = respond({'message': 'Hello'});

      await expectLater(
        coolify.restart('app1'),
        failsWith(PlatformFailure.unexpectedResponse),
      );
    });
  });

  group('listDeployments', () {
    test('reads every field', () async {
      final (coolify, _) = respond({
        'count': 1,
        'deployments': [
          {
            'deployment_uuid': 'dep1',
            'status': 'finished',
            'created_at': '2026-12-22T10:15:30.000000Z',
            'commit': 'abc123',
            'commit_message': 'fix: contoh',
            'restart_only': true,
            'rollback': true,
            'pull_request_id': 7,
          },
        ],
      });
      final deployment = (await coolify.listDeployments('app1')).single;

      expect(deployment.id, 'dep1');
      expect(deployment.status, DeploymentStatus.finished);
      expect(deployment.createdAt, DateTime.utc(2026, 12, 22, 10, 15, 30));
      expect(deployment.commit, 'abc123');
      expect(deployment.commitMessage, 'fix: contoh');
      expect(deployment.isRestart, isTrue);
      expect(deployment.isRollback, isTrue);
      expect(deployment.pullRequestId, 7);
    });

    test('accepts a deployment with only an id', () async {
      final (coolify, _) = respond({
        'deployments': [
          {'deployment_uuid': 'dep1'},
        ],
      });
      final deployment = (await coolify.listDeployments('app1')).single;

      expect(deployment.status, DeploymentStatus.unknown);
      expect(deployment.createdAt, isNull);
      expect(deployment.commit, isNull);
      expect(deployment.isRestart, isFalse);
      expect(deployment.isRollback, isFalse);
      expect(deployment.pullRequestId, isNull);
    });

    test('leaves out an unresolved commit and pull request 0', () async {
      final (coolify, _) = respond({
        'deployments': [
          {'deployment_uuid': 'dep1', 'commit': 'HEAD', 'pull_request_id': 0},
        ],
      });
      final deployment = (await coolify.listDeployments('app1')).single;

      expect(deployment.commit, isNull);
      expect(deployment.pullRequestId, isNull);
    });

    test('reads a time without a zone as UTC', () async {
      final (coolify, _) = respond({
        'deployments': [
          {'deployment_uuid': 'dep1', 'created_at': '2026-12-22 10:15:30'},
        ],
      });
      final deployment = (await coolify.listDeployments('app1')).single;

      expect(deployment.createdAt, DateTime.utc(2026, 12, 22, 10, 15, 30));
    });

    final statuses = {
      'queued': DeploymentStatus.queued,
      'in_progress': DeploymentStatus.inProgress,
      'finished': DeploymentStatus.finished,
      'failed': DeploymentStatus.failed,
      'cancelled-by-user': DeploymentStatus.cancelled,
      'skipped': DeploymentStatus.skipped,
      'something-new': DeploymentStatus.unknown,
    };
    statuses.forEach((text, expected) {
      test('reads the status $text', () async {
        final (coolify, _) = respond({
          'deployments': [
            {'deployment_uuid': 'dep1', 'status': text},
          ],
        });

        final deployments = await coolify.listDeployments('app1');
        expect(deployments.single.status, expected);
      });
    });
  });

  group('getLogs', () {
    test('returns the text', () async {
      final (coolify, _) = respond({'logs': 'baris 1\nbaris 2 ✓'});

      expect(await coolify.getLogs('app1'), 'baris 1\nbaris 2 ✓');
    });

    test('says when the app has no container', () async {
      final (coolify, _) = respond({
        'message': 'Application is not running.',
      }, 400);

      await expectLater(
        coolify.getLogs('app1'),
        failsWith(PlatformFailure.appNotRunning),
      );
    });
  });

  group('failures', () {
    final responses = {
      (401, 'Unauthenticated.'): PlatformFailure.invalidToken,
      (400, 'Invalid token.'): PlatformFailure.invalidToken,
      (400, 'UUID is required.'): PlatformFailure.unexpectedResponse,
      (403, 'API is disabled.'): PlatformFailure.apiDisabled,
      (403, 'You are not allowed to access the API.'):
          PlatformFailure.addressNotAllowed,
      (403, 'Missing required permissions: deploy'):
          PlatformFailure.missingPermission,
      (403, 'This action is unauthorized.'): PlatformFailure.forbidden,
      (404, 'Application not found.'): PlatformFailure.notFound,
      (429, 'Deployment queue is full.'): PlatformFailure.busy,
      (503, 'Service unavailable.'): PlatformFailure.serverError,
    };
    responses.forEach((response, expected) {
      final (code, message) = response;
      test('reports $code "$message" as ${expected.name}', () async {
        final (coolify, _) = respond({'message': message}, code);

        await expectLater(
          coolify.deploy('app1'),
          failsWith(expected, serverMessage: message),
        );
      });
    });

    for (final code in [200, 404]) {
      test('does not accept a web page with status $code', () async {
        final coolify = adapter(
          (_) async => http.Response('<html>Router</html>', code),
        );

        await expectLater(
          coolify.listApps(),
          failsWith(PlatformFailure.unexpectedResponse),
        );
      });
    }

    test('reports where a redirect to another address leads', () async {
      final coolify = adapter(
        (_) async => http.Response(
          '',
          301,
          headers: {'location': 'https://coolify.example.com/api/v1/deploy'},
        ),
      );

      await expectLater(
        coolify.deploy('app1'),
        throwsA(
          isA<PlatformException>()
              .having((e) => e.failure, 'failure', PlatformFailure.redirected)
              .having(
                (e) => e.redirectTarget,
                'redirectTarget',
                Uri.parse('https://coolify.example.com'),
              ),
        ),
      );
    });

    final errors = <Object, PlatformFailure>{
      const SocketException('refused'): PlatformFailure.unreachable,
      http.ClientException('closed'): PlatformFailure.unreachable,
      const HandshakeException('bad certificate'):
          PlatformFailure.secureConnectionFailed,
    };
    errors.forEach((error, expected) {
      test('reports ${error.runtimeType} as ${expected.name}', () async {
        final coolify = adapter((_) async => throw error);

        await expectLater(coolify.listApps(), failsWith(expected));
      });
    });

    test('gives up when the server does not answer', () async {
      final coolify = adapter((_) => Completer<http.Response>().future);

      await expectLater(
        coolify.listApps(),
        failsWith(PlatformFailure.timedOut),
      );
    });
  });
}
