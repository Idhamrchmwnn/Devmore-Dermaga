import 'dart:async';

import 'package:dermaga/src/servers/connection_tester.dart';

class FakeConnectionTester implements ConnectionTester {
  ConnectionResult result = const ConnectionResult(
    ConnectionStatus.connected,
    version: '4.1.0',
  );

  /// When set, a test stays in progress until this completes.
  Completer<void>? gate;

  final List<(Uri, String)> calls = [];

  @override
  Future<ConnectionResult> test(Uri baseUrl, String token) async {
    calls.add((baseUrl, token));
    await gate?.future;
    return result;
  }
}
