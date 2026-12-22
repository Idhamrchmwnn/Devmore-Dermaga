import 'package:dermaga/src/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> pumpApp(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
}) async {
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  await tester.pumpWidget(const ProviderScope(child: DermagaApp()));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the empty state in English', (tester) async {
    await pumpApp(tester);

    expect(find.text('Dermaga'), findsOneWidget);
    expect(find.text('No servers yet'), findsOneWidget);
  });

  testWidgets('shows the empty state in Indonesian', (tester) async {
    await pumpApp(tester, locale: const Locale('id', 'ID'));

    expect(find.text('Belum ada server'), findsOneWidget);
    expect(find.text('No servers yet'), findsNothing);
  });

  testWidgets('falls back to English for unsupported locales', (tester) async {
    await pumpApp(tester, locale: const Locale('fr'));

    expect(find.text('No servers yet'), findsOneWidget);
  });

  testWidgets('follows the system dark theme', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await pumpApp(tester);

    final context = tester.element(find.text('No servers yet'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('No servers yet'), findsOneWidget);
  });
}
