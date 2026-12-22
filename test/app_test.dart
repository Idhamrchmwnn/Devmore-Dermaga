import 'package:dermaga/src/app.dart';
import 'package:dermaga/src/servers/server.dart';
import 'package:dermaga/src/servers/server_providers.dart';
import 'package:dermaga/src/storage/app_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_token_vault.dart';
import 'support/memory_database.dart';

Future<void> pumpApp(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  AppDatabase? database,
}) async {
  final appDatabase = database ?? memoryDatabase();
  addTearDown(appDatabase.close);
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        appDatabaseProvider.overrideWithValue(appDatabase),
        tokenVaultProvider.overrideWithValue(FakeTokenVault()),
      ],
      child: const DermagaApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<Server> addServer(WidgetTester tester, String name, String url) {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(DermagaApp)),
  );
  return container
      .read(serverRepositoryProvider)
      .add(
        name: name,
        baseUrl: Uri.parse(url),
        platform: ServerPlatform.coolify,
        token: 'fake-token',
      );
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

  testWidgets('lists a server as soon as it is added', (tester) async {
    await pumpApp(tester);

    await addServer(tester, 'Home lab', 'http://192.168.1.10:8000');
    await tester.pumpAndSettle();

    expect(find.text('Home lab'), findsOneWidget);
    expect(find.text('http://192.168.1.10:8000'), findsOneWidget);
    expect(find.text('No servers yet'), findsNothing);
  });

  testWidgets('offers a retry when the server list cannot be read', (
    tester,
  ) async {
    final database = memoryDatabase();
    await database.customStatement('ALTER TABLE servers RENAME TO broken');
    await pumpApp(tester, database: database);

    expect(find.text('Could not load your servers'), findsOneWidget);
    expect(find.text('No servers yet'), findsNothing);

    await database.customStatement('ALTER TABLE broken RENAME TO servers');
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('No servers yet'), findsOneWidget);
  });
}
