import 'package:workmanager/workmanager.dart';

import 'alert_schedule.dart';

class WorkmanagerAlertSchedule implements AlertSchedule {
  WorkmanagerAlertSchedule([Workmanager? plugin])
    : _plugin = plugin ?? Workmanager();

  /// Android remembers this name, so changing it leaves the old work running.
  static const _name = 'deployment-check';

  final Workmanager _plugin;

  @override
  Future<bool> isActive() => _plugin.isScheduledByUniqueName(_name);

  @override
  Future<void> start() => _plugin.registerPeriodicTask(
    _name,
    _name,
    // The shortest that Android allows.
    frequency: const Duration(minutes: 15),
    constraints: Constraints(networkType: NetworkType.connected),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
  );

  @override
  Future<void> stop() => _plugin.cancelByUniqueName(_name);
}
