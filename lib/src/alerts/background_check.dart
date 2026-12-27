import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workmanager/workmanager.dart';

import '../servers/server_providers.dart';
import 'alert_providers.dart';

/// Android starts this without the rest of the app.
@pragma('vm:entry-point')
void runBackgroundWork() {
  DartPluginRegistrant.ensureInitialized();
  Workmanager().executeTask((_, _) async {
    await runDeploymentCheck(ProviderContainer());
    // The next period is the retry. An earlier one would only drain the
    // battery.
    return true;
  });
}

/// Never throws. Closes [container] and its database.
Future<void> runDeploymentCheck(ProviderContainer container) async {
  try {
    await container.read(deploymentAlertCheckerProvider).check();
  } catch (_) {
    // Nobody is watching, and the alerts screen shows the last full check.
  } finally {
    // Android stops this process right after, so wait for the database.
    await container.read(appDatabaseProvider).close();
    container.dispose();
  }
}
