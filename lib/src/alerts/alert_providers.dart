import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../apps/app_providers.dart';
import '../servers/server_providers.dart';
import '../storage/app_database.dart';
import 'alert_notifier.dart';
import 'alert_schedule.dart';
import 'alert_store.dart';
import 'deployment_alert_checker.dart';
import 'local_alert_notifier.dart';
import 'workmanager_alert_schedule.dart';

final alertNotifierProvider = Provider<AlertNotifier>(
  (ref) => LocalAlertNotifier(),
);

final alertScheduleProvider = Provider<AlertSchedule>(
  (ref) => WorkmanagerAlertSchedule(),
);

final alertStoreProvider = Provider<AlertStore>(
  (ref) => AlertStore(ref.watch(appDatabaseProvider)),
);

final deploymentAlertCheckerProvider = Provider<DeploymentAlertChecker>(
  (ref) => DeploymentAlertChecker(
    servers: ref.watch(serverRepositoryProvider),
    connector: ref.watch(serverConnectorProvider),
    store: ref.watch(alertStoreProvider),
    notifier: ref.watch(alertNotifierProvider),
  ),
);

@immutable
class AlertsState {
  const AlertsState({
    required this.isOn,
    required this.isAllowed,
    required this.checks,
  });

  final bool isOn;

  /// Whether Android lets Dermaga show notifications.
  final bool isAllowed;

  /// By server id. Servers that were never checked are missing.
  final Map<String, ServerCheckRow> checks;
}

final alertsProvider =
    AsyncNotifierProvider.autoDispose<AlertsNotifier, AlertsState>(
      AlertsNotifier.new,
      retry: (_, _) => null,
    );

class AlertsNotifier extends AsyncNotifier<AlertsState> {
  @override
  Future<AlertsState> build() async => AlertsState(
    isOn: await ref.watch(alertScheduleProvider).isActive(),
    isAllowed: await ref.watch(alertNotifierProvider).isAllowed(),
    checks: await ref.watch(alertStoreProvider).checks(),
  );

  /// Returns false when the user does not allow notifications.
  Future<bool> turnOn() async {
    final notifier = ref.read(alertNotifierProvider);
    final store = ref.read(alertStoreProvider);
    final schedule = ref.read(alertScheduleProvider);

    if (!await notifier.requestPermission()) return false;
    // Do not report what failed while the alerts were off.
    await store.clear();
    await schedule.start();
    if (ref.mounted) ref.invalidateSelf();
    return true;
  }

  Future<void> turnOff() async {
    await ref.read(alertScheduleProvider).stop();
    if (ref.mounted) ref.invalidateSelf();
  }
}
