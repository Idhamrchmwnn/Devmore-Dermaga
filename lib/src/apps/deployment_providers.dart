import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../platform/platform_adapter.dart';
import 'app_providers.dart';

/// The part of the deployment history that was loaded so far, newest first.
@immutable
class DeploymentHistory {
  const DeploymentHistory({
    required this.deployments,
    required this.nextSkip,
    required this.hasMore,
  });

  final List<Deployment> deployments;

  /// How many deployments the server has already sent.
  final int nextSkip;
  final bool hasMore;
}

final deploymentHistoryProvider = AsyncNotifierProvider.autoDispose
    .family<DeploymentHistoryNotifier, DeploymentHistory, AppKey>(
      DeploymentHistoryNotifier.new,
      // For the same reasons as in [appsProvider].
      retry: (_, _) => null,
    );

class DeploymentHistoryNotifier extends AsyncNotifier<DeploymentHistory> {
  DeploymentHistoryNotifier(this._key);

  static const pageSize = 20;

  final AppKey _key;

  @override
  Future<DeploymentHistory> build() async {
    final connector = ref.watch(serverConnectorProvider);
    return _append(const [], 0, await _load(connector, 0));
  }

  /// Adds the next page. Throws when that fails, and keeps what was loaded.
  Future<void> loadMore() async {
    final before = state.value;
    if (before == null || !before.hasMore || state.isLoading) return;

    final page = await _load(
      ref.read(serverConnectorProvider),
      before.nextSkip,
    );
    // A refresh meanwhile started again from the newest deployment.
    if (!ref.mounted || state.isLoading || !identical(state.value, before)) {
      return;
    }
    state = AsyncData(_append(before.deployments, before.nextSkip, page));
  }

  Future<List<Deployment>> _load(ServerConnector connector, int skip) async {
    final adapter = await connector.connect(_key.server);
    return adapter.listDeployments(_key.appId, skip: skip, take: pageSize);
  }

  DeploymentHistory _append(
    List<Deployment> loaded,
    int skip,
    List<Deployment> page,
  ) {
    // A deployment that started meanwhile moves older ones to the next page,
    // so that page can repeat some.
    final ids = {for (final deployment in loaded) deployment.id};
    return DeploymentHistory(
      deployments: [
        ...loaded,
        for (final deployment in page)
          if (ids.add(deployment.id)) deployment,
      ],
      nextSkip: skip + page.length,
      hasMore: page.length >= pageSize,
    );
  }
}
