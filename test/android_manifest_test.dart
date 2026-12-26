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

  // Without these, local_auth fails on every phone or crashes on Android 8 and
  // below. Only a real phone would show it.
  test('the activity can show the biometric prompt', () {
    final activity = File(
      'android/app/src/main/kotlin/com/devmore/dermaga/MainActivity.kt',
    ).readAsStringSync();
    expect(
      activity,
      contains('class MainActivity : FlutterFragmentActivity()'),
    );

    for (final folder in ['values', 'values-night']) {
      final styles = File('android/app/src/main/res/$folder/styles.xml')
          .readAsStringSync();
      for (final name in ['LaunchTheme', 'NormalTheme']) {
        expect(
          styles,
          contains(RegExp('<style name="$name" parent="Theme.AppCompat.')),
          reason: '$name in $folder',
        );
      }
    }
  });
}
