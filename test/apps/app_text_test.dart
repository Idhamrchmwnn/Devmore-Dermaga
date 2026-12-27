import 'dart:ui';

import 'package:dermaga/l10n/app_localizations.dart';
import 'package:dermaga/src/apps/app_text.dart';
import 'package:dermaga/src/platform/platform_adapter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    final l10n = lookupAppLocalizations(locale);

    test('names every state and health differently in $locale', () {
      final texts = {
        for (final state in AppState.values)
          for (final health in AppHealth.values)
            if (state != AppState.stopped)
              appStatusText(l10n, AppStatus(state, health)),
      };

      expect(
        texts,
        hasLength((AppState.values.length - 1) * AppHealth.values.length),
      );
    });

    test('explains failures the user can fix differently in $locale', () {
      const failures = [
        PlatformFailure.invalidToken,
        PlatformFailure.missingPermission,
        PlatformFailure.apiDisabled,
        PlatformFailure.addressNotAllowed,
        PlatformFailure.forbidden,
        PlatformFailure.redirected,
        PlatformFailure.busy,
        PlatformFailure.unexpectedResponse,
        PlatformFailure.serverError,
        PlatformFailure.secureConnectionFailed,
        PlatformFailure.timedOut,
        PlatformFailure.unreachable,
      ];
      final messages = {
        for (final failure in failures)
          appListFailureText(
            l10n,
            PlatformException(
              failure,
              redirectTarget: Uri.parse('https://new.example.com'),
            ),
          ),
        appListFailureText(l10n, StateError('keystore')),
      };

      expect(messages, hasLength(failures.length + 1));
    });
  }

  for (final locale in AppLocalizations.supportedLocales) {
    final l10n = lookupAppLocalizations(locale);

    test('explains failures that only logs have in $locale', () {
      String text(PlatformFailure failure) =>
          appLogsFailureText(l10n, PlatformException(failure));

      expect(
        text(PlatformFailure.missingPermission),
        allOf(contains('read:sensitive'), contains(l10n.logsPermissionGuide)),
      );
      expect(text(PlatformFailure.appNotRunning), l10n.logsNotRunning);
      expect(text(PlatformFailure.notFound), l10n.appNotFound);
      expect(text(PlatformFailure.timedOut), l10n.connectionTimedOut);
      expect(
        appLogsFailureText(l10n, StateError('keystore')),
        l10n.tokenUnavailable,
      );
    });

    test('warns that a request may have arrived in $locale', () {
      // Every other failure means that the server did not start anything.
      const uncertain = {
        PlatformFailure.timedOut,
        PlatformFailure.unreachable,
        PlatformFailure.serverError,
        PlatformFailure.unexpectedResponse,
      };
      final warning = l10n.actionUncertain('').trim();

      for (final failure in PlatformFailure.values) {
        expect(
          appActionFailureText(
            l10n,
            PlatformException(
              failure,
              redirectTarget: Uri.parse('https://new.example.com'),
            ),
          ).contains(warning),
          uncertain.contains(failure),
          reason: failure.name,
        );
      }
      expect(
        appActionFailureText(l10n, StateError('keystore')),
        l10n.tokenUnavailable,
      );
    });
  }

  final english = lookupAppLocalizations(const Locale('en'));

  test('leaves out the old health of a stopped app', () {
    expect(
      appStatusText(
        english,
        const AppStatus(AppState.stopped, AppHealth.unhealthy),
      ),
      'Stopped',
    );
  });

  test('leaves out an unknown health', () {
    expect(
      appStatusText(english, const AppStatus(AppState.running)),
      'Running',
    );
  });

  test('asks for the deploy permission when an action needs it', () {
    expect(
      appActionFailureText(
        english,
        const PlatformException(PlatformFailure.missingPermission),
      ),
      contains('no deploy permission'),
    );
  });

  test('repeats why the server refused an action', () {
    expect(
      appActionFailureText(
        english,
        const PlatformException(
          PlatformFailure.rejected,
          serverMessage: 'Unauthorized to deploy this application.',
        ),
      ),
      contains('Unauthorized to deploy this application.'),
    );
  });

  test('says so when an app is gone from the server', () {
    const gone = PlatformException(PlatformFailure.notFound);

    expect(appStatusFailureText(english, gone), english.appNotFound);
    expect(appActionFailureText(english, gone), english.appNotFound);
  });
}
