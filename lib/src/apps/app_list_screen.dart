import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../platform/platform_adapter.dart';
import '../servers/server.dart';
import '../ui/message_view.dart';
import '../ui/notice.dart';
import 'app_detail_screen.dart';
import 'app_providers.dart';
import 'app_status_icon.dart';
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

  Future<void> _open(PlatformApp app) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AppDetailScreen(server: widget.server, app: app),
      ),
    );
    // A deploy or restart may have changed the status.
    if (mounted) await _refresh();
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
          onOpen: _open,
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
    required this.onOpen,
  });

  final List<PlatformApp> apps;

  /// Why the last update failed. [apps] is older than that.
  final Object? failure;
  final bool isLoading;
  final Future<void> Function() onRefresh;
  final void Function(PlatformApp app) onOpen;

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
                      itemBuilder: (context, index) => _AppTile(
                        apps[index],
                        key: ValueKey(apps[index].id),
                        onTap: () => onOpen(apps[index]),
                      ),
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
  const _AppTile(this.app, {super.key, required this.onTap});

  final PlatformApp app;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: AppStatusIcon(app.status),
      title: Text(app.name),
      subtitle: Text(appStatusText(AppLocalizations.of(context), app.status)),
      onTap: onTap,
    );
  }
}
