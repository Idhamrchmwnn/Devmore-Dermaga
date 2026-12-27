/// The periodic check. It goes on after Dermaga is closed and after a restart
/// of the phone, and is also the only record of whether alerts are on.
abstract interface class AlertSchedule {
  Future<bool> isActive();

  Future<void> start();

  Future<void> stop();
}
