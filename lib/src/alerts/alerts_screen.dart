import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../servers/server.dart';
import '../servers/server_providers.dart';
import '../storage/app_database.dart';
import '../ui/date_time_text.dart';
import '../ui/message_view.dart';
import '../ui/notice.dart';
import 'alert_providers.dart';

class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key});

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  late final AppLifecycleListener _lifecycle;
  bool _isChanging = false;
  bool _hasFailed = false;

  /// The user just refused, so explain it even though alerts are still off.
  bool _wasRefused = false;

  @override
  void initState() {
    super.initState();
    // The user may come back from the Android settings, and a check may have
    // run meanwhile.
    _lifecycle = AppLifecycleListener(onResume: _refresh);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _refresh() => ref.invalidate(alertsProvider);

  Future<void> _change({required bool turnOn}) async {
    final alerts = ref.read(alertsProvider.notifier);
    setState(() {
      _isChanging = true;
      _hasFailed = false;
      _wasRefused = false;
    });
    var hasFailed = false;
    var wasRefused = false;
    try {
      if (turnOn) {
        wasRefused = !await alerts.turnOn();
      } else {
        await alerts.turnOff();
      }
    } catch (_) {
      hasFailed = true;
    }
    if (!mounted) return;
    setState(() {
      _isChanging = false;
      _hasFailed = hasFailed;
      _wasRefused = wasRefused;
    });
    if (hasFailed || wasRefused) _refresh();
  }

  Future<void> _openSettings() async {
    try {
      await ref.read(alertNotifierProvider).openSettings();
    } catch (_) {
      if (mounted) setState(() => _hasFailed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.alertsTitle)),
      body: switch (ref.watch(alertsProvider)) {
        AsyncValue(value: final alerts?) => _buildLoaded(l10n, alerts),
        AsyncValue(hasError: true) => MessageView(
          icon: Icons.error_outline,
          title: l10n.alertsErrorTitle,
          body: l10n.alertsErrorBody,
          action: FilledButton(
            onPressed: _refresh,
            child: Text(l10n.retryAction),
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _buildLoaded(AppLocalizations l10n, AlertsState alerts) {
    final servers = ref.watch(serversProvider).value ?? const <Server>[];
    final httpServers = [
      for (final server in servers)
        if (server.baseUrl.isScheme('http')) server.name,
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_hasFailed) ...[
          Notice(icon: Icons.error_outline, text: l10n.alertsChangeFailed),
          const SizedBox(height: 16),
        ],
        if (!alerts.isAllowed && (alerts.isOn || _wasRefused)) ...[
          Notice(
            icon: Icons.notifications_off_outlined,
            text: l10n.alertsBlocked,
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _openSettings,
            child: Text(l10n.alertsOpenSettings),
          ),
          const SizedBox(height: 16),
        ],
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.alertsSwitch),
          value: alerts.isOn,
          onChanged: _isChanging ? null : (value) => _change(turnOn: value),
        ),
        const SizedBox(height: 8),
        Text(l10n.alertsExplanation),
        if (httpServers.isNotEmpty) ...[
          const SizedBox(height: 16),
          Notice(
            icon: Icons.lock_open_outlined,
            text: l10n.alertsHttpWarning(httpServers.join(', ')),
          ),
        ],
        if (alerts.isOn) ...[
          const SizedBox(height: 16),
          for (final server in servers)
            ListTile(
              key: ValueKey(server.id),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.dns_outlined),
              title: Text(server.name),
              subtitle: Text(_checkText(l10n, alerts.checks[server.id])),
            ),
        ],
      ],
    );
  }

  String _checkText(AppLocalizations l10n, ServerCheckRow? check) => [
    switch (check?.completedAt) {
      final time? => l10n.alertsLastChecked(dateTimeText(context, time)),
      null => l10n.alertsNeverChecked,
    },
    if (check?.failed ?? false) l10n.alertsCheckFailed,
  ].join('\n');
}
