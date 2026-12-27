import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/device_auth.dart';
import '../platform/platform_adapter.dart';
import '../servers/server.dart';
import '../ui/notice.dart';
import 'app_logs_screen.dart';
import 'app_providers.dart';
import 'app_status_icon.dart';
import 'app_text.dart';
import 'deployment_history_screen.dart';

enum _AppAction { deploy, restart }

class AppDetailScreen extends ConsumerStatefulWidget {
  const AppDetailScreen({super.key, required this.server, required this.app});

  final Server server;

  /// As the list last saw it. Its status is shown until a newer one arrives.
  final PlatformApp app;

  @override
  ConsumerState<AppDetailScreen> createState() => _AppDetailScreenState();
}

class _AppDetailScreenState extends ConsumerState<AppDetailScreen> {
  late final AppLifecycleListener _lifecycle;
  final _scroll = ScrollController();

  /// From the confirmation until the server has answered.
  bool _isBusy = false;

  /// While waiting for the server, so not during the confirmation.
  bool _isSending = false;
  ({String text, bool isError})? _result;

  AppKey get _key => (server: widget.server, appId: widget.app.id);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final provider = appStatusProvider(_key);
    ref.invalidate(provider);
    try {
      await ref.read(provider.future);
    } catch (_) {
      // The screen shows the failure from the provider.
    }
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    // A deployment may have finished meanwhile.
    if (mounted) await _refresh();
  }

  Future<void> _start(_AppAction action) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final deviceAuth = ref.read(deviceAuthProvider);
    final connector = ref.read(serverConnectorProvider);
    final app = widget.app;
    final server = widget.server;

    setState(() => _isBusy = true);
    final isConfirmed = await _confirm(action);
    if (!mounted) return;
    if (!isConfirmed) return setState(() => _isBusy = false);

    final auth = await deviceAuth.authenticate(
      DeviceAuthPrompt(
        title: l10n.authTitle,
        hint: l10n.authHint,
        reason: switch (action) {
          _AppAction.deploy => l10n.deployAuthReason(app.name, server.name),
          _AppAction.restart => l10n.restartAuthReason(app.name, server.name),
        },
        cancelLabel: l10n.cancelAction,
      ),
    );
    // Someone who left the screen meanwhile no longer sees what would start.
    if (!mounted) return;
    if (auth != DeviceAuthResult.confirmed) {
      final text = switch (auth) {
        DeviceAuthResult.notSetUp => l10n.authNotSetUp,
        DeviceAuthResult.lockedOut => l10n.authLockedOut,
        DeviceAuthResult.failed => l10n.authFailed,
        DeviceAuthResult.confirmed || DeviceAuthResult.cancelled => null,
      };
      return _showResult(text == null ? null : (text: text, isError: true));
    }

    setState(() {
      _isSending = true;
      _result = null;
    });
    ({String text, bool isError}) result;
    try {
      final adapter = await connector.connect(server);
      switch (action) {
        case _AppAction.deploy:
          await adapter.deploy(app.id);
          result = (text: l10n.deployQueued, isError: false);
        case _AppAction.restart:
          await adapter.restart(app.id);
          result = (text: l10n.restartQueued, isError: false);
      }
    } catch (error) {
      result = (text: appActionFailureText(l10n, error), isError: true);
    }

    if (!mounted) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.actionResultFor(app.name, result.text))),
      );
      return;
    }
    _showResult(result);
    await _refresh();
  }

  /// Results appear at the top, which may be out of sight on a small screen.
  void _showResult(({String text, bool isError})? result) {
    setState(() {
      _isBusy = false;
      _isSending = false;
      _result = result;
    });
    if (result != null && _scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<bool> _confirm(_AppAction action) async {
    final l10n = AppLocalizations.of(context);
    final app = widget.app.name;
    final server = widget.server.name;
    final (title, body, label) = switch (action) {
      _AppAction.deploy => (
        l10n.deployTitle(app),
        l10n.deployBody(server),
        l10n.deployAction,
      ),
      _AppAction.restart => (
        l10n.restartTitle(app),
        l10n.restartBody(server),
        l10n.restartAction,
      ),
    };

    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelAction),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(label),
          ),
        ],
      ),
    );
    return isConfirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(appStatusProvider(_key));
    final status = current.value ?? widget.app.status;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.app.name),
        actions: [
          IconButton(
            tooltip: l10n.refreshAction,
            onPressed: current.isLoading ? null : _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          // Keeps its height so the content does not jump.
          SizedBox(
            height: 4,
            child: current.isLoading || _isSending
                ? const LinearProgressIndicator()
                : null,
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  if (_result case final result?) ...[
                    Notice(
                      icon: result.isError
                          ? Icons.error_outline
                          : Icons.check_circle_outline,
                      text: result.text,
                      isError: result.isError,
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (current.error case final error?) ...[
                    Notice(
                      icon: Icons.sync_problem_outlined,
                      text: l10n.appsOutdated(
                        appStatusFailureText(l10n, error),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: AppStatusIcon(status),
                    title: Text(appStatusText(l10n, status)),
                    subtitle: Text(widget.server.name),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _isBusy ? null : () => _start(_AppAction.deploy),
                    icon: const Icon(Icons.rocket_launch_outlined),
                    label: Text(l10n.deployAction),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _isBusy
                        ? null
                        : () => _start(_AppAction.restart),
                    icon: const Icon(Icons.restart_alt),
                    label: Text(l10n.restartAction),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.history),
                    title: Text(l10n.deploymentsTitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _open(
                      DeploymentHistoryScreen(
                        server: widget.server,
                        app: widget.app,
                      ),
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.article_outlined),
                    title: Text(l10n.logsTitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _open(
                      AppLogsScreen(server: widget.server, app: widget.app),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
