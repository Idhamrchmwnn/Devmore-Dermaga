import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:workmanager/workmanager.dart';

import 'src/alerts/background_check.dart';
import 'src/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    // On every start, because an update of the app moves the function.
    await Workmanager().initialize(runBackgroundWork);
  } catch (_) {
    // Only the alerts depend on this.
  }
  runApp(const ProviderScope(child: DermagaApp()));
}
