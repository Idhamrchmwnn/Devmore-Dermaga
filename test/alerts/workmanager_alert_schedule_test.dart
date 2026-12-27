import 'package:dermaga/src/alerts/workmanager_alert_schedule.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workmanager/workmanager.dart';

class _FakeWorkmanager implements Workmanager {
  final Set<String> scheduled = {};
  Duration? frequency;
  Constraints? constraints;

  @override
  Future<void> registerPeriodicTask(
    String uniqueName,
    String taskName, {
    Duration? frequency,
    Duration? flexInterval,
    Map<String, dynamic>? inputData,
    Duration? initialDelay,
    Constraints? constraints,
    ExistingPeriodicWorkPolicy? existingWorkPolicy,
    BackoffPolicy? backoffPolicy,
    Duration? backoffPolicyDelay,
    String? tag,
    ForegroundServiceConfig? foregroundServiceConfig,
  }) async {
    scheduled.add(uniqueName);
    this.frequency = frequency;
    this.constraints = constraints;
  }

  @override
  Future<bool> isScheduledByUniqueName(String uniqueName) async =>
      scheduled.contains(uniqueName);

  @override
  Future<void> cancelByUniqueName(String uniqueName) async =>
      scheduled.remove(uniqueName);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  test('starts, reports, and stops the same periodic work', () async {
    final plugin = _FakeWorkmanager();
    final schedule = WorkmanagerAlertSchedule(plugin);
    expect(await schedule.isActive(), isFalse);

    await schedule.start();
    expect(await schedule.isActive(), isTrue);
    expect(plugin.frequency, const Duration(minutes: 15));
    expect(plugin.constraints!.networkType, NetworkType.connected);

    await schedule.stop();
    expect(await schedule.isActive(), isFalse);
  });
}
