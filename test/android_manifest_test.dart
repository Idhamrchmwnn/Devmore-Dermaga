import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // Flutter's template only grants this to debug and profile builds.
  test('release builds may use the network', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();

    expect(
      manifest,
      contains(
        '<uses-permission android:name="android.permission.INTERNET" />',
      ),
    );
  });
}
