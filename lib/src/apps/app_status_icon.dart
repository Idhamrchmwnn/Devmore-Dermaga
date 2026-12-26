import 'package:material_ui/material_ui.dart';

import '../platform/platform_adapter.dart';

/// Always show the status as text too, so color is never the only sign.
class AppStatusIcon extends StatelessWidget {
  const AppStatusIcon(this.status, {super.key});

  final AppStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (icon, color) = switch (status) {
      AppStatus(state: AppState.stopped) => (
        Icons.stop_circle_outlined,
        colors.onSurfaceVariant,
      ),
      AppStatus(state: AppState.degraded) ||
      AppStatus(
        health: AppHealth.unhealthy,
      ) => (Icons.error_outline, colors.error),
      AppStatus(state: AppState.running) => (
        Icons.check_circle_outline,
        colors.primary,
      ),
      AppStatus(state: AppState.starting || AppState.restarting) => (
        Icons.pending_outlined,
        colors.onSurfaceVariant,
      ),
      AppStatus(state: AppState.paused) => (
        Icons.pause_circle_outline,
        colors.onSurfaceVariant,
      ),
      AppStatus(state: AppState.unknown) => (
        Icons.help_outline,
        colors.onSurfaceVariant,
      ),
    };
    return Icon(icon, color: color);
  }
}
