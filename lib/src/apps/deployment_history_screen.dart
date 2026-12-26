import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../platform/platform_adapter.dart';
import '../servers/server.dart';
import '../ui/message_view.dart';
import '../ui/notice.dart';
import 'app_providers.dart';
import 'app_text.dart';
import 'deployment_providers.dart';
import 'deployment_text.dart';

class DeploymentHistoryScreen extends ConsumerStatefulWidget {
  const DeploymentHistoryScreen({
    super.key,
    required this.server,
    required this.app,
  });

  final Server server;
  final PlatformApp app;

  @override
  ConsumerState<DeploymentHistoryScreen> createState() =>
      _DeploymentHistoryScreenState();
}

class _DeploymentHistoryScreenState
    extends ConsumerState<DeploymentHistoryScreen> {
  late final AppLifecycleListener _lifecycle;
  bool _isLoadingMore = false;

  /// Why the last attempt to load older deployments failed.
  Object? _loadMoreError;

  AppKey get _key => (server: widget.server, appId: widget.app.id);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Starts again from the newest deployment.
  Future<void> _refresh() async {
    final provider = deploymentHistoryProvider(_key);
    setState(() => _loadMoreError = null);
    ref.invalidate(provider);
    try {
      await ref.read(provider.future);
    } catch (_) {
      // The screen shows the failure from the provider.
    }
  }

  Future<void> _loadMore() async {
    setState(() {
      _isLoadingMore = true;
      _loadMoreError = null;
    });
    Object? failure;
    try {
      await ref.read(deploymentHistoryProvider(_key).notifier).loadMore();
    } catch (error) {
      failure = error;
    }
    if (!mounted) return;
    setState(() {
      _isLoadingMore = false;
      _loadMoreError = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final history = ref.watch(deploymentHistoryProvider(_key));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.deploymentsTitle),
        actions: [
          IconButton(
            tooltip: l10n.refreshAction,
            onPressed: history.isLoading ? null : _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: switch (history) {
        AsyncValue(value: final loaded?) => _buildLoaded(
          l10n,
          loaded,
          failure: history.error,
          isLoading: history.isLoading,
        ),
        AsyncValue(isLoading: true) => const Center(
          child: CircularProgressIndicator(),
        ),
        AsyncValue(:final error) => MessageView(
          icon: Icons.error_outline,
          title: l10n.deploymentsErrorTitle,
          body: appStatusFailureText(l10n, error!),
          action: FilledButton(
            onPressed: _refresh,
            child: Text(l10n.retryAction),
          ),
        ),
      },
    );
  }

  Widget _buildLoaded(
    AppLocalizations l10n,
    DeploymentHistory history, {
    required Object? failure,
    required bool isLoading,
  }) {
    final deployments = history.deployments;

    return Column(
      children: [
        // Keeps its height so the list does not jump.
        SizedBox(
          height: 4,
          child: isLoading ? const LinearProgressIndicator() : null,
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (failure != null)
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverToBoxAdapter(
                      child: Notice(
                        icon: Icons.sync_problem_outlined,
                        text: l10n.appsOutdated(
                          appStatusFailureText(l10n, failure),
                        ),
                      ),
                    ),
                  ),
                if (deployments.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: MessageView(
                      icon: Icons.history,
                      title: l10n.deploymentsEmptyTitle,
                      body: l10n.deploymentsEmptyBody,
                    ),
                  )
                else ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: Text(
                        '${widget.app.name} · ${widget.server.name}',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                  ),
                  SliverList.builder(
                    itemCount: deployments.length,
                    itemBuilder: (context, index) => _DeploymentTile(
                      deployments[index],
                      key: ValueKey(deployments[index].id),
                    ),
                  ),
                  SliverSafeArea(
                    top: false,
                    minimum: const EdgeInsets.all(16),
                    sliver: SliverToBoxAdapter(
                      child: history.hasMore
                          ? _buildLoadMore(l10n, isRefreshing: isLoading)
                          : null,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadMore(AppLocalizations l10n, {required bool isRefreshing}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_loadMoreError case final error?) ...[
            Notice(
              icon: Icons.error_outline,
              text: appStatusFailureText(l10n, error),
            ),
            const SizedBox(height: 8),
          ],
          OutlinedButton(
            onPressed: _isLoadingMore || isRefreshing ? null : _loadMore,
            child: _isLoadingMore
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.deploymentsLoadMore),
          ),
        ],
      );
}

class _DeploymentTile extends StatelessWidget {
  const _DeploymentTile(this.deployment, {super.key});

  final Deployment deployment;

  @override
  Widget build(BuildContext context) {
    final commit = deploymentCommitText(deployment);

    return ListTile(
      leading: _DeploymentStatusIcon(deployment.status),
      title: Text(
        deploymentStatusText(AppLocalizations.of(context), deployment),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (commit != null)
            Text(commit, maxLines: 2, overflow: TextOverflow.ellipsis),
          Text(_time(context)),
        ],
      ),
    );
  }

  /// In the time zone and clock format of this phone.
  String _time(BuildContext context) {
    final time = deployment.createdAt?.toLocal();
    if (time == null) return AppLocalizations.of(context).deploymentTimeUnknown;
    final material = MaterialLocalizations.of(context);
    final date = material.formatShortDate(time);
    final clock = material.formatTimeOfDay(
      TimeOfDay.fromDateTime(time),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return '$date, $clock';
  }
}

/// The status is always shown as text too, so color is never the only sign.
class _DeploymentStatusIcon extends StatelessWidget {
  const _DeploymentStatusIcon(this.status);

  final DeploymentStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (icon, color) = switch (status) {
      DeploymentStatus.queued => (Icons.schedule, colors.onSurfaceVariant),
      DeploymentStatus.inProgress => (
        Icons.pending_outlined,
        colors.onSurfaceVariant,
      ),
      DeploymentStatus.finished => (Icons.check_circle_outline, colors.primary),
      DeploymentStatus.failed => (Icons.error_outline, colors.error),
      DeploymentStatus.cancelled => (
        Icons.cancel_outlined,
        colors.onSurfaceVariant,
      ),
      DeploymentStatus.skipped => (Icons.skip_next, colors.onSurfaceVariant),
      DeploymentStatus.unknown => (Icons.help_outline, colors.onSurfaceVariant),
    };
    return Icon(icon, color: color);
  }
}
