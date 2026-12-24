import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../platform/platform_adapter.dart';

/// Sends requests to the API of one Coolify server and turns every failure
/// into a [PlatformException].
class CoolifyClient {
  const CoolifyClient({
    required this.baseUrl,
    required this.token,
    this.createClient = http.Client.new,
    this.timeout = const Duration(seconds: 15),
  });

  final Uri baseUrl;
  final String token;
  final http.Client Function() createClient;
  final Duration timeout;

  /// Returns the body of a 200 response. [path] comes after `/api/v1`.
  Future<String> send(
    String method,
    List<String> path, {
    Map<String, String>? query,
  }) async {
    final url = baseUrl.replace(
      pathSegments: ['api', 'v1', ...path],
      queryParameters: query,
    );
    final request = http.Request(method, url)
      ..headers['Authorization'] = 'Bearer $token'
      ..headers['Accept'] = 'application/json'
      // A redirect could send the token to another server.
      ..followRedirects = false;

    final client = createClient();
    try {
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
      final body = utf8.decode(response.bodyBytes, allowMalformed: true);
      if (response.statusCode == 200) return body;
      throw _failure(response, body);
    } on TimeoutException {
      throw const PlatformException(PlatformFailure.timedOut);
    } on TlsException {
      throw const PlatformException(PlatformFailure.secureConnectionFailed);
    } on IOException {
      throw const PlatformException(PlatformFailure.unreachable);
    } on http.ClientException {
      throw const PlatformException(PlatformFailure.unreachable);
    } finally {
      // Also aborts a request that is still running after a timeout.
      client.close();
    }
  }

  PlatformException _failure(http.Response response, String body) {
    final status = response.statusCode;
    if (status >= 300 && status < 400) return _redirect(response);

    final message = _message(body);
    return PlatformException(switch ((status, message)) {
      (>= 500, _) => PlatformFailure.serverError,
      (401, _) || (400, 'Invalid token.') => PlatformFailure.invalidToken,
      (400, 'Application is not running.') => PlatformFailure.appNotRunning,
      (403, 'API is disabled.') => PlatformFailure.apiDisabled,
      (403, 'You are not allowed to access the API.') =>
        PlatformFailure.addressNotAllowed,
      (403, final text?) when text.startsWith('Missing required permissions') =>
        PlatformFailure.missingPermission,
      (403, _) => PlatformFailure.forbidden,
      // Without a message, the 404 page is not from Coolify.
      (404, _?) => PlatformFailure.notFound,
      (429, _) => PlatformFailure.busy,
      _ => PlatformFailure.unexpectedResponse,
    }, serverMessage: message);
  }

  PlatformException _redirect(http.Response response) {
    final location = Uri.tryParse(response.headers['location'] ?? '');
    final target = location == null ? baseUrl : baseUrl.resolveUri(location);
    final isSameServer =
        target.scheme == baseUrl.scheme &&
        target.host == baseUrl.host &&
        target.port == baseUrl.port;
    if (isSameServer) {
      return const PlatformException(PlatformFailure.unexpectedResponse);
    }
    return PlatformException(
      PlatformFailure.redirected,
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
