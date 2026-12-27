import 'package:material_ui/material_ui.dart';

/// In the time zone and clock format of this phone.
String dateTimeText(BuildContext context, DateTime time) {
  final local = time.toLocal();
  final material = MaterialLocalizations.of(context);
  final date = material.formatShortDate(local);
  final clock = material.formatTimeOfDay(
    TimeOfDay.fromDateTime(local),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
  return '$date, $clock';
}
