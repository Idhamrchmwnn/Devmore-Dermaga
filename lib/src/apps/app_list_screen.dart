import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../platform/platform_adapter.dart';
import '../servers/server.dart';
import '../ui/message_view.dart';
import '../ui/notice.dart';
import 'app_providers.dart';
import 'app_text.dart';

class AppListScreen extends ConsumerStatefulWidget {
  const AppListScreen({super.key, required this.server});

  final Server server;

  @override
  ConsumerState<AppListScreen> createState() => _AppListScreenState();
}

class _AppListScreenState extends ConsumerState<AppListScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // The status may have changed while Dermaga was in the background.
    _lifecycle = AppLifecycleListener(onResume: _refresh);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final provider = appsProvider(widget.server);
    ref.invalidate(provider);
    try {
      await ref.read(provider.future);
    } catch (_) {
      // The screen shows the failure from the provider.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final apps = ref.watch(appsProvider(widget.server));

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.server.name),
        actions: [
          IconButton(
            tooltip: l10n.refreshAction,
            onPressed: apps.isLoading ? null : _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: switch (apps) {
        AsyncValue(value: final loaded?) => _LoadedApps(
          apps: loaded,
          failure: apps.error,
          isLoading: apps.isLoading,
          onRefresh: _refresh,
        ),
        AsyncValue(isLoading: true) => const Center(
          child: CircularProgressIndicator(),
        ),
        AsyncValue(:final error) => MessageView(
          icon: Icons.error_outline,
          title: l10n.appsErrorTitle,
          body: appListFailureText(l10n, error!),
          action: FilledButton(
            onPressed: _refresh,
            child: Text(l10n.retryAction),
          ),
        ),
      },
    );
  }
}

class _LoadedApps extends StatelessWidget {
  const _LoadedApps({
    required this.apps,
    required this.failure,
    required this.isLoading,
    required this.onRefresh,
  });

  final List<PlatformApp> apps;

  /// Why the last update failed. [apps] is older than that.
  final Object? failure;
  final bool isLoading;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        // Keeps its height so the list does not jump.
        SizedBox(
          height: 4,
          child: isLoading ? const LinearProgressIndicator() : null,
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (failure case final failure?)
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverToBoxAdapter(
                      child: Notice(
                        icon: Icons.sync_problem_outlined,
                        text: l10n.appsOutdated(
                          appListFailureText(l10n, failure),
                        ),
                      ),
                    ),
                  ),
                if (apps.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: MessageView(
                      icon: Icons.apps_outlined,
                      title: l10n.appsEmptyTitle,
                      body: l10n.appsEmptyBody,
                    ),
                  )
                else
                  SliverSafeArea(
                    top: false,
                    sliver: SliverList.builder(
                      itemCount: apps.length,
                      itemBuilder: (context, index) =>
                          _AppTile(key: ValueKey(apps[index].id), apps[index]),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AppTile extends StatelessWidget {
  const _AppTile(this.app, {super.key});

  final PlatformApp app;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // The text below says the same, so color is never the only sign.
    final (icon, color) = switch (app.status) {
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

    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(app.name),
      subtitle: Text(appStatusText(AppLocalizations.of(context), app.status)),
    );
  }
}
