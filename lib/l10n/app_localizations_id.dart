// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Dermaga';

  @override
  String get homeEmptyTitle => 'Belum ada server';

  @override
  String get homeEmptyBody =>
      'Server kamu akan muncul di sini. Versi ini belum bisa menambah server.';

  @override
  String get homeErrorTitle => 'Daftar server gagal dimuat';

  @override
  String get homeErrorBody =>
      'Daftar yang tersimpan di HP ini tidak bisa dibaca.';

  @override
  String get retryAction => 'Coba lagi';
}
