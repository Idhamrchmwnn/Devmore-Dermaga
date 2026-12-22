enum ConnectionStatus {
  connected,
  invalidToken,
  missingReadPermission,
  apiDisabled,

  /// The server only accepts API requests from certain IP addresses.
  addressNotAllowed,
  forbidden,
  redirected,
  notCoolify,
  serverError,
  secureConnectionFailed,
  timedOut,
  unreachable,
}

class ConnectionResult {
  const ConnectionResult(this.status, {this.version, this.redirectTarget});

  final ConnectionStatus status;

  /// Set when [status] is [ConnectionStatus.connected].
  final String? version;

  /// Set when [status] is [ConnectionStatus.redirected].
  final Uri? redirectTarget;
}

abstract interface class ConnectionTester {
  /// Checks the address and token without changing anything on the server.
  /// Reports failures in the result instead of throwing.
  Future<ConnectionResult> test(Uri baseUrl, String token);
}
