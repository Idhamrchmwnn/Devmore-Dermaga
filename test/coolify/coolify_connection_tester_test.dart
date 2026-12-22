import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dermaga/src/coolify/coolify_connection_tester.dart';
import 'package:dermaga/src/servers/connection_tester.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final baseUrl = Uri.parse('http://192.168.1.10:8000');

  Future<ConnectionResult> run(MockClientHandler handler) =>
      CoolifyConnectionTester(
        createClient: () => MockClient(handler),
        timeout: const Duration(milliseconds: 50),
      ).test(baseUrl, '1|fake-token');

  Future<ConnectionResult> respond(
    int status,
    String body, {
    Map<String, String> headers = const {},
  }) => run((_) async => http.Response(body, status, headers: headers));

  String message(String text) => jsonEncode({'message': text});

  test('asks for the version with the token as a bearer header', () async {
    late http.Request sent;
    await run((request) async {
      sent = request;
      return http.Response('4.1.0', 200);
    });

    expect(sent.method, 'GET');
    expect(sent.url.toString(), 'http://192.168.1.10:8000/api/v1/version');
    expect(sent.headers['Authorization'], 'Bearer 1|fake-token');
  });

  test('never follows a redirect, so the token stays on this server', () async {
    late http.Request sent;
    await run((request) async {
      sent = request;
      return http.Response('4.1.0', 200);
    });

    expect(sent.followRedirects, isFalse);
  });

  for (final version in ['4.1.0', 'v4.0.0', '4.0.0-beta.420', '"4.1.0"\n']) {
    test('accepts the version response ${jsonEncode(version)}', () async {
      final result = await respond(200, version);

      expect(result.status, ConnectionStatus.connected);
      expect(result.version, version.replaceAll(RegExp(r'["\nv]'), ''));
    });
  }

  test('does not accept a page from another application', () async {
    final result = await respond(200, '<html>Router login 1.2.3</html>');

    expect(result.status, ConnectionStatus.notCoolify);
  });

  final failures = {
    (401, message('Unauthenticated.')): ConnectionStatus.invalidToken,
    (400, message('Invalid token.')): ConnectionStatus.invalidToken,
    (403, message('API is disabled.')): ConnectionStatus.apiDisabled,
    (403, message('You are not allowed to access the API.')):
        ConnectionStatus.addressNotAllowed,
    (403, message('Missing required permissions: read')):
        ConnectionStatus.missingReadPermission,
    (403, '<html>Blocked</html>'): ConnectionStatus.forbidden,
    (403, '["unexpected"]'): ConnectionStatus.forbidden,
    (404, 'Not found'): ConnectionStatus.notCoolify,
    (500, 'Server error'): ConnectionStatus.serverError,
    (503, 'Starting'): ConnectionStatus.serverError,
  };
  failures.forEach((response, expected) {
    test('reports ${response.$1} ${response.$2} as ${expected.name}', () async {
      final result = await respond(response.$1, response.$2);

      expect(result.status, expected);
    });
  });

  test('reports where a redirect to another address leads', () async {
    final result = await respond(
      301,
      '',
      headers: {'location': 'https://coolify.example.com/api/v1/version'},
    );

    expect(result.status, ConnectionStatus.redirected);
    expect(result.redirectTarget, Uri.parse('https://coolify.example.com'));
  });

  test('treats a redirect to its own login page as not Coolify', () async {
    final result = await respond(302, '', headers: {'location': '/login'});

    expect(result.status, ConnectionStatus.notCoolify);
  });

  final errors = <Object, ConnectionStatus>{
    const SocketException('refused'): ConnectionStatus.unreachable,
    http.ClientException('closed'): ConnectionStatus.unreachable,
    const HandshakeException('bad certificate'):
        ConnectionStatus.secureConnectionFailed,
  };
  errors.forEach((error, expected) {
    test('reports ${error.runtimeType} as ${expected.name}', () async {
      final result = await run((_) async => throw error);

      expect(result.status, expected);
    });
  });

  test('gives up when the server does not answer', () async {
    final result = await run((_) => Completer<http.Response>().future);

    expect(result.status, ConnectionStatus.timedOut);
  });
}
