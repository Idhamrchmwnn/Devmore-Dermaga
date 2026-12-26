import 'package:dermaga/l10n/app_localizations.dart';
import 'package:dermaga/src/apps/deployment_text.dart';
import 'package:dermaga/src/platform/platform_adapter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Deployment deployment({
  DeploymentStatus status = DeploymentStatus.finished,
  bool isRestart = false,
  bool isRollback = false,
  int? pullRequestId,
  String? commit,
  String? commitMessage,
}) => Deployment(
  id: 'dep1',
  status: status,
  createdAt: null,
  isRestart: isRestart,
  isRollback: isRollback,
  pullRequestId: pullRequestId,
  commit: commit,
  commitMessage: commitMessage,
);

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    final l10n = lookupAppLocalizations(locale);

    test('names every deployment status differently in $locale', () {
      final texts = {
        for (final status in DeploymentStatus.values)
          deploymentStatusText(l10n, deployment(status: status)),
      };

      expect(texts, hasLength(DeploymentStatus.values.length));
    });
  }

  final english = lookupAppLocalizations(const Locale('en'));

  test('names the kind of a deployment that is not a normal one', () {
    expect(
      deploymentStatusText(english, deployment(isRestart: true)),
      'Finished · Restart only',
    );
    expect(
      deploymentStatusText(english, deployment(isRollback: true)),
      'Finished · Rollback',
    );
    expect(
      deploymentStatusText(english, deployment(pullRequestId: 1234)),
      'Finished · Preview of PR #1234',
    );
  });

  test('shortens the commit and its message', () {
    expect(
      deploymentCommitText(
        deployment(
          commit: '0123456789abcdef0123456789abcdef01234567',
          commitMessage: 'fix: contoh\n\nPenjelasan panjang.',
        ),
      ),
      '0123456 · fix: contoh',
    );
  });

  test('leaves out an unknown commit', () {
    expect(deploymentCommitText(deployment()), isNull);
    expect(
      deploymentCommitText(deployment(commit: ' ', commitMessage: '\n')),
      isNull,
    );
    expect(deploymentCommitText(deployment(commit: 'v1')), 'v1');
  });
}
