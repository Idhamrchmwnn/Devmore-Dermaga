import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../servers/add_server_screen.dart';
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const AddServerScreen()),
        ),
        icon: const Icon(Icons.add),
        label: Text(l10n.addServerAction),
      ),
    );
  }
}

class _ServerList extends StatelessWidget {
  const _ServerList({required this.servers});

  final List<Server> servers;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      // Keeps the last server clear of the add button.
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: servers.length,
      itemBuilder: (context, index) {
        final server = servers[index];
        return ListTile(
          key: ValueKey(server.id),
          leading: const Icon(Icons.dns_outlined),
          title: Text(server.name),
          subtitle: Text(server.baseUrl.toString()),
          trailing: _ServerMenu(server: server),
        );
      },
    );
  }
}

class _ServerMenu extends ConsumerWidget {
  const _ServerMenu({required this.server});

  final Server server;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return PopupMenuButton<void>(
      tooltip: l10n.serverOptionsTooltip(server.name),
      itemBuilder: (_) => [
        PopupMenuItem(
          onTap: () => _confirmRemoval(context, ref),
          child: Text(l10n.removeServerAction),
        ),
      ],
    );
  }

  Future<void> _confirmRemoval(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(serverRepositoryProvider);

    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(l10n.removeServerTitle(server.name)),
        content: Text(l10n.removeServerBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelAction),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.removeServerConfirm),
          ),
        ],
      ),
    );
    if (isConfirmed != true) return;

    try {
      await repository.remove(server.id);
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.removeServerFailed(server.name))),
      );
    }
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
