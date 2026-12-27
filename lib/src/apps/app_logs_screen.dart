import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../platform/platform_adapter.dart';
import '../servers/server.dart';
import '../ui/message_view.dart';
import '../ui/notice.dart';
import 'app_providers.dart';
import 'app_text.dart';
import 'log_providers.dart';

/// Explains the risk first. Nothing is requested before the user agrees.
class AppLogsScreen extends ConsumerStatefulWidget {
  const AppLogsScreen({super.key, required this.server, required this.app});

  final Server server;
  final PlatformApp app;

  @override
  ConsumerState<AppLogsScreen> createState() => _AppLogsScreenState();
}

class _AppLogsScreenState extends ConsumerState<AppLogsScreen> {
  late final AppLifecycleListener _lifecycle;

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

  Future<void> _refresh() async {
    if (!ref.read(logConsentProvider).contains(widget.server.id)) return;
    final provider = appLogsProvider(_key);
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
    final isAllowed = ref.watch(logConsentProvider).contains(widget.server.id);
    if (!isAllowed) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.logsTitle)),
        body: _buildExplanation(l10n),
      );
    }

    final logs = ref.watch(appLogsProvider(_key));
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.logsTitle),
        actions: [
          IconButton(
            tooltip: l10n.refreshAction,
            onPressed: logs.isLoading ? null : _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: switch (logs) {
        AsyncValue(value: final text?) => _buildLoaded(
          l10n,
          text,
          failure: logs.error,
          isLoading: logs.isLoading,
        ),
        AsyncValue(isLoading: true) => const Center(
          child: CircularProgressIndicator(),
        ),
        AsyncValue(:final error) => MessageView(
          icon: Icons.error_outline,
          title: l10n.logsErrorTitle,
          body: appLogsFailureText(l10n, error!),
          action: FilledButton(
            onPressed: _refresh,
            child: Text(l10n.retryAction),
          ),
        ),
      },
    );
  }

  Widget _buildExplanation(AppLocalizations l10n) => MessageView(
    icon: Icons.privacy_tip_outlined,
    title: l10n.logsRiskTitle,
    body: '${l10n.logsRiskBody}\n\n${l10n.logsPermissionGuide}',
    action: Column(
      children: [
        if (widget.server.baseUrl.scheme == 'http') ...[
          Notice(icon: Icons.lock_open_outlined, text: l10n.logsHttpWarning),
          const SizedBox(height: 16),
        ],
        FilledButton(
          onPressed: () =>
              ref.read(logConsentProvider.notifier).allow(widget.server.id),
          child: Text(l10n.logsShowAction),
        ),
      ],
    ),
  );

  Widget _buildLoaded(
    AppLocalizations l10n,
    String text, {
    required Object? failure,
    required bool isLoading,
  }) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Keeps its height so the text does not jump.
        SizedBox(
          height: 4,
          child: isLoading ? const LinearProgressIndicator() : null,
        ),
        Expanded(
          child: text.isEmpty && failure == null
              ? MessageView(
                  icon: Icons.article_outlined,
                  title: l10n.logsEmptyTitle,
                  body: l10n.logsEmptyBody,
                )
              : LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    // Starts at the newest lines, which are at the end.
                    reverse: true,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: SafeArea(
                        top: false,
                        minimum: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              '${widget.app.name} · ${widget.server.name}',
                              style: theme.textTheme.titleSmall,
                            ),
                            Text(
                              l10n.logsLineLimit(logLineCount),
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 16),
                            SelectableText(
                              text,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontFamily: 'monospace',
                              ),
                            ),
                            // Below the text, where the screen starts.
                            if (failure != null) ...[
                              const SizedBox(height: 16),
                              Notice(
                                icon: Icons.sync_problem_outlined,
                                text: l10n.logsOutdated(
                                  appLogsFailureText(l10n, failure),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
