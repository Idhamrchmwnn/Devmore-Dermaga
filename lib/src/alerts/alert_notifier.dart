import 'package:flutter/foundation.dart';

import '../platform/platform_adapter.dart';
import '../servers/server.dart';

@immutable
class DeploymentFailure {
  const DeploymentFailure({
    required this.server,
    required this.app,
    required this.deployment,
  });

  final Server server;
  final PlatformApp app;
  final Deployment deployment;
}

/// Shows failures as notifications on this phone.
abstract interface class AlertNotifier {
  Future<bool> isAllowed();

  /// Asks the user if needed. Returns whether notifications are allowed.
  Future<bool> requestPermission();

  /// Opens the Android settings for the notifications of this app.
  Future<void> openSettings();

  Future<void> show(DeploymentFailure failure);
}
