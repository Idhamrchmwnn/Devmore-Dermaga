import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // Tokens are encrypted with a key that never leaves the phone, so a restored
  // copy could not be read and would only expose the server list.
  test('Android does not back up or transfer app data', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:allowBackup="false"'));
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );

    final rules = File('android/app/src/main/res/xml/data_extraction_rules.xml')
        .readAsStringSync();
    final transfer = rules.split('<device-transfer>').last;
    for (final domain in ['root', 'file', 'database', 'sharedpref']) {
      expect(transfer, contains('<exclude domain="$domain" path="." />'));
    }
  });
}
