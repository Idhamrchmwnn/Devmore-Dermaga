import '../../l10n/app_localizations.dart';
import '../platform/platform_adapter.dart';

/// The status, and what kind of deployment it was when that is not a normal
/// one.
String deploymentStatusText(AppLocalizations l10n, Deployment deployment) => [
  switch (deployment.status) {
    DeploymentStatus.queued => l10n.deploymentQueued,
    DeploymentStatus.inProgress => l10n.deploymentInProgress,
    DeploymentStatus.finished => l10n.deploymentFinished,
    DeploymentStatus.failed => l10n.deploymentFailed,
    DeploymentStatus.cancelled => l10n.deploymentCancelled,
    DeploymentStatus.skipped => l10n.deploymentSkipped,
    DeploymentStatus.unknown => l10n.deploymentUnknown,
  },
  if (deployment.isRestart) l10n.deploymentRestart,
  if (deployment.isRollback) l10n.deploymentRollback,
  if (deployment.pullRequestId case final id?) l10n.deploymentPreview('$id'),
].join(' · ');

/// The short commit and the first line of its message. Null when the server
/// sent neither.
String? deploymentCommitText(Deployment deployment) {
  final commit = deployment.commit?.trim() ?? '';
  final message = deployment.commitMessage?.trim().split('\n').first.trim();
  final parts = [
    if (commit.isNotEmpty) commit.length > 7 ? commit.substring(0, 7) : commit,
    if (message != null && message.isNotEmpty) message,
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}
