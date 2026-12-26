import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'local_device_auth.dart';

enum DeviceAuthResult {
  confirmed,
  cancelled,

  /// The phone has no screen lock and no biometrics.
  notSetUp,

  /// Too many failed attempts.
  lockedOut,
  failed,
}

/// The texts of the system prompt, already translated.
@immutable
class DeviceAuthPrompt {
  const DeviceAuthPrompt({
    required this.title,
    required this.hint,
    required this.reason,
    required this.cancelLabel,
  });

  final String title;
  final String hint;

  /// What the user is about to allow.
  final String reason;
  final String cancelLabel;
}

/// Asks the owner of this phone to confirm with biometrics or the screen lock.
abstract interface class DeviceAuth {
  /// Never throws. Only go on after [DeviceAuthResult.confirmed].
  Future<DeviceAuthResult> authenticate(DeviceAuthPrompt prompt);
}

final deviceAuthProvider = Provider<DeviceAuth>((ref) => LocalDeviceAuth());
