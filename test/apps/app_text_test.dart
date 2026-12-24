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
}
