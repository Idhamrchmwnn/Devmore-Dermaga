import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps API tokens apart from the rest of the server data.
abstract interface class TokenVault {
  /// Returns null when there is no token, which also happens after the system
  /// discards the encryption key. Ask the user to enter the token again.
  Future<String?> read(String serverId);

  Future<void> write(String serverId, String token);

  Future<void> delete(String serverId);
}

/// Encrypts tokens with a key held in the Android Keystore.
class SecureTokenVault implements TokenVault {
  const SecureTokenVault(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String serverId) => _storage.read(key: _key(serverId));

  @override
  Future<void> write(String serverId, String token) =>
      _storage.write(key: _key(serverId), value: token);

  @override
  Future<void> delete(String serverId) => _storage.delete(key: _key(serverId));

  String _key(String serverId) => 'server_token_$serverId';
}
