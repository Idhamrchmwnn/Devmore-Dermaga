import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../servers/connection_tester.dart';

/// Calls `GET /api/v1/version`, which needs a token with the `read` permission.
///
/// Coolify has no harmless way to check the `deploy` permission, so a
/// successful test says nothing about it.
class CoolifyConnectionTester implements ConnectionTester {
  const CoolifyConnectionTester({
    this.createClient = http.Client.new,
    this.timeout = const Duration(seconds: 15),
  });

  final http.Client Function() createClient;
  final Duration timeout;

  static final _version = RegExp(r'^"?v?(\d+\.\d+[0-9A-Za-z.+-]*)"?$');

  @override
  Future<ConnectionResult> test(Uri baseUrl, String token) async {
    final request = http.Request('GET', baseUrl.resolve('/api/v1/version'))
      ..headers['Authorization'] = 'Bearer $token'
      // A redirect could send the token to another server.
      ..followRedirects = false;

    final client = createClient();
    try {
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
      return _read(response, baseUrl);
    } on TimeoutException {
      return const ConnectionResult(ConnectionStatus.timedOut);
    } on TlsException {
      return const ConnectionResult(ConnectionStatus.secureConnectionFailed);
    } on IOException {
      return const ConnectionResult(ConnectionStatus.unreachable);
    } on http.ClientException {
      return const ConnectionResult(ConnectionStatus.unreachable);
    } finally {
      // Also aborts a request that is still running after a timeout.
      client.close();
    }
  }

  ConnectionResult _read(http.Response response, Uri baseUrl) {
    final status = response.statusCode;
    if (status == 200) {
      final version = _version.firstMatch(response.body.trim())?.group(1);
      return version == null
          ? const ConnectionResult(ConnectionStatus.notCoolify)
          : ConnectionResult(ConnectionStatus.connected, version: version);
    }
    if (status >= 300 && status < 400) return _readRedirect(response, baseUrl);
    if (status >= 500) {
      return const ConnectionResult(ConnectionStatus.serverError);
    }
    return ConnectionResult(switch ((status, _message(response.body))) {
      (401, _) || (400, 'Invalid token.') => ConnectionStatus.invalidToken,
      (403, 'API is disabled.') => ConnectionStatus.apiDisabled,
      (403, 'You are not allowed to access the API.') =>
        ConnectionStatus.addressNotAllowed,
      (403, final message?)
          when message.startsWith('Missing required permissions') =>
        ConnectionStatus.missingReadPermission,
      (403, _) => ConnectionStatus.forbidden,
      _ => ConnectionStatus.notCoolify,
    });
  }

  ConnectionResult _readRedirect(http.Response response, Uri baseUrl) {
    final location = Uri.tryParse(response.headers['location'] ?? '');
    final target = location == null ? baseUrl : baseUrl.resolveUri(location);
    final isSameServer =
        target.scheme == baseUrl.scheme &&
        target.host == baseUrl.host &&
        target.port == baseUrl.port;
    if (isSameServer) {
      return const ConnectionResult(ConnectionStatus.notCoolify);
    }
    return ConnectionResult(
      ConnectionStatus.redirected,
      redirectTarget: Uri(
        scheme: target.scheme,
        host: target.host,
        port: target.hasPort ? target.port : null,
      ),
    );
  }

  String? _message(String body) {
    try {
      return switch (jsonDecode(body)) {
        {'message': final String message} => message,
        _ => null,
      };
    } on FormatException {
      return null;
    }
  }
}
