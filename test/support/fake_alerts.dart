import 'package:dermaga/src/alerts/alert_notifier.dart';
import 'package:dermaga/src/alerts/alert_schedule.dart';

class FakeAlertNotifier implements AlertNotifier {
  bool allowed = true;

  /// What the user answers when Android asks.
  bool answer = true;
  int permissionRequests = 0;
  int settingsOpened = 0;
  Object? showError;
  final List<DeploymentFailure> shown = [];

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return allowed = answer;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;

  @override
  Future<void> show(DeploymentFailure failure) async {
    if (showError case final error?) throw error;
    shown.add(failure);
  }
}

class FakeAlertSchedule implements AlertSchedule {
  bool active = false;
  Object? startError;

  @override
  Future<bool> isActive() async => active;

  @override
  Future<void> start() async {
    if (startError case final error?) throw error;
    active = true;
  }

  @override
  Future<void> stop() async => active = false;
}
