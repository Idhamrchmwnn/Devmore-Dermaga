import 'package:flutter/foundation.dart';

/// Stored by name in the database, so renaming a value needs a migration.
enum ServerPlatform { coolify }

/// A server the user added. The token is left out on purpose: read it from the
/// repository only when a request needs it.
@immutable
class Server {
  const Server({
    required this.id,
    required this.name,
    required this.baseUrl,
    required this.platform,
  });

  final String id;
  final String name;
  final Uri baseUrl;
  final ServerPlatform platform;

  @override
  bool operator ==(Object other) =>
      other is Server &&
      other.id == id &&
      other.name == name &&
      other.baseUrl == baseUrl &&
      other.platform == platform;

  @override
  int get hashCode => Object.hash(id, name, baseUrl, platform);
}
