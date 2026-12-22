enum ServerAddressError { missing, unsupportedScheme, invalid, credentials }

/// Reads the address a user typed or pasted. Exactly one of [uri] and [error]
/// is set.
class ServerAddress {
  const ServerAddress._({this.uri, this.error});

  /// Keeps only the scheme, host, and port, so a pasted dashboard link works.
  factory ServerAddress.parse(String input) {
    final text = input.trim();
    if (text.isEmpty) {
      return const ServerAddress._(error: ServerAddressError.missing);
    }
    if (!_scheme.hasMatch(text)) {
      return const ServerAddress._(error: ServerAddressError.unsupportedScheme);
    }
    final uri = Uri.tryParse(text);
    if (uri == null || !_host.hasMatch(uri.host) || !_hasValidPort(uri)) {
      return const ServerAddress._(error: ServerAddressError.invalid);
    }
    if (uri.userInfo.isNotEmpty) {
      return const ServerAddress._(error: ServerAddressError.credentials);
    }
    return ServerAddress._(
      uri: Uri(
        scheme: uri.scheme,
        host: uri.host,
        port: uri.hasPort ? uri.port : null,
      ),
    );
  }

  static final _scheme = RegExp('^https?://', caseSensitive: false);

  /// A host name, an IPv4 address, or an IPv6 address without its brackets.
  static final _host = RegExp(r'^([a-z0-9._-]+|[0-9a-f:.]+)$');

  static bool _hasValidPort(Uri uri) => uri.port > 0 && uri.port <= 65535;

  final Uri? uri;
  final ServerAddressError? error;
}
