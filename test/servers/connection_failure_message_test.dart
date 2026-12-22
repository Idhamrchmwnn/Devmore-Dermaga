import 'package:dermaga/l10n/app_localizations.dart';
import 'package:dermaga/src/servers/add_server_screen.dart';
import 'package:dermaga/src/servers/connection_tester.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    test('explains every failure differently in $locale', () {
      final l10n = lookupAppLocalizations(locale);
      final failures = ConnectionStatus.values.toSet()
        ..remove(ConnectionStatus.connected);

      final messages = {
        for (final status in failures)
          connectionFailureMessage(
            l10n,
            ConnectionResult(
              status,
              redirectTarget: Uri.parse('https://new.example.com'),
            ),
          ),
      };

      expect(messages, hasLength(failures.length));
    });
  }
}
