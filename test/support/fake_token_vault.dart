import 'package:dermaga/src/servers/token_vault.dart';

class FakeTokenVault implements TokenVault {
  final Map<String, String> tokens = {};
  Object? readError;
  Object? deleteError;

  @override
  Future<String?> read(String serverId) async {
    if (readError case final error?) throw error;
    return tokens[serverId];
  }

  @override
  Future<void> write(String serverId, String token) async {
    tokens[serverId] = token;
  }

  @override
  Future<void> delete(String serverId) async {
    if (deleteError case final error?) throw error;
    tokens.remove(serverId);
  }
}
