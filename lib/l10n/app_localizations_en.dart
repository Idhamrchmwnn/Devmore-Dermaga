// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Dermaga';

  @override
  String get homeEmptyTitle => 'No servers yet';

  @override
  String get homeEmptyBody =>
      'Your servers will appear here. Adding one is not available in this version yet.';

  @override
  String get homeErrorTitle => 'Could not load your servers';

  @override
  String get homeErrorBody => 'The list saved on this phone could not be read.';

  @override
  String get retryAction => 'Try again';
}
