import 'package:http/http.dart' as http;

import '../platform/platform_adapter.dart';
import '../servers/connection_tester.dart';
import 'coolify_client.dart';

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
    final client = CoolifyClient(
      baseUrl: baseUrl,
      token: token,
      createClient: createClient,
      timeout: timeout,
    );
    try {
      final body = await client.send('GET', ['version']);
      final version = _version.firstMatch(body.trim())?.group(1);
      return version == null
          ? const ConnectionResult(ConnectionStatus.notCoolify)
          : ConnectionResult(ConnectionStatus.connected, version: version);
    } on PlatformException catch (e) {
      return ConnectionResult(
        _status(e.failure),
        redirectTarget: e.redirectTarget,
      );
    }
  }

  ConnectionStatus _status(PlatformFailure failure) => switch (failure) {
    PlatformFailure.invalidToken => ConnectionStatus.invalidToken,
    PlatformFailure.missingPermission => ConnectionStatus.missingReadPermission,
    PlatformFailure.apiDisabled => ConnectionStatus.apiDisabled,
    PlatformFailure.addressNotAllowed => ConnectionStatus.addressNotAllowed,
    PlatformFailure.forbidden => ConnectionStatus.forbidden,
    PlatformFailure.redirected => ConnectionStatus.redirected,
    PlatformFailure.serverError => ConnectionStatus.serverError,
    PlatformFailure.secureConnectionFailed =>
      ConnectionStatus.secureConnectionFailed,
    PlatformFailure.timedOut => ConnectionStatus.timedOut,
    PlatformFailure.unreachable => ConnectionStatus.unreachable,
    PlatformFailure.notFound ||
    PlatformFailure.busy ||
    PlatformFailure.rejected ||
    PlatformFailure.appNotRunning ||
    PlatformFailure.unexpectedResponse => ConnectionStatus.notCoolify,
  };
}
