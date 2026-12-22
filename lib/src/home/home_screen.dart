import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../servers/server.dart';
import '../servers/server_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: switch (ref.watch(serversProvider)) {
        AsyncValue(value: final servers?) when servers.isNotEmpty =>
          _ServerList(servers: servers),
        AsyncValue(hasValue: true) => _Message(
          icon: Icons.dns_outlined,
          title: l10n.homeEmptyTitle,
          body: l10n.homeEmptyBody,
        ),
        AsyncValue(hasError: true) => _Message(
          icon: Icons.error_outline,
          title: l10n.homeErrorTitle,
          body: l10n.homeErrorBody,
          action: FilledButton(
            onPressed: () => ref.invalidate(serversProvider),
            child: Text(l10n.retryAction),
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _ServerList extends StatelessWidget {
  const _ServerList({required this.servers});

  final List<Server> servers;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: servers.length,
      itemBuilder: (context, index) {
        final server = servers[index];
        return ListTile(
          key: ValueKey(server.id),
          leading: const Icon(Icons.dns_outlined),
          title: Text(server.name),
          subtitle: Text(server.baseUrl.toString()),
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.body,
    this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(icon, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (action case final action?) ...[
              const SizedBox(height: 16),
              action,
            ],
          ],
        ),
      ),
    );
  }
}
