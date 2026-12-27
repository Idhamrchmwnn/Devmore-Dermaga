import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_providers.dart';

/// How many lines the log screen shows.
const logLineCount = 200;

/// The ids of the servers whose logs the user agreed to read. Kept in memory
/// only, so Dermaga explains the risk again after it was closed.
final logConsentProvider = NotifierProvider<LogConsentNotifier, Set<String>>(
  LogConsentNotifier.new,
);

class LogConsentNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void allow(String serverId) => state = {...state, serverId};
}

/// The last lines an app printed. They may contain secrets, so never write
/// them to storage or to the console.
final appLogsProvider = FutureProvider.autoDispose.family<String, AppKey>(
  (ref, key) async {
    final adapter = await ref
        .watch(serverConnectorProvider)
        .connect(key.server);
    final logs = await adapter.getLogs(key.appId, lines: logLineCount);
    return _toPlainText(logs);
  },
  // For the same reasons as in [appsProvider].
  retry: (_, _) => null,
);

/// Colors and cursor movements that only mean something in a terminal.
final _terminalCodes = RegExp(r'\x1B\[[0-?]*[ -/]*[@-~]');

String _toPlainText(String logs) =>
    logs.replaceAll(_terminalCodes, '').replaceAll('\r\n', '\n').trimRight();
