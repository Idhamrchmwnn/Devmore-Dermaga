import 'dart:async';

import 'package:dermaga/src/servers/connection_tester.dart';
import 'package:dermaga/src/storage/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_connection_tester.dart';
import '../support/fake_token_vault.dart';
import '../support/memory_database.dart';
import '../support/pump_app.dart';

void main() {
  late AppDatabase database;
  late FakeTokenVault vault;
  late FakeConnectionTester connection;

  setUp(() {
    database = memoryDatabase();
    vault = FakeTokenVault();
    connection = FakeConnectionTester();
  });

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> openForm(WidgetTester tester, {Locale? locale}) async {
    await pumpApp(
      tester,
      locale: locale ?? const Locale('en'),
      database: database,
      vault: vault,
      connectionTester: connection,
    );
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
  }

  Future<void> fillAndSubmit(
    WidgetTester tester, {
    String name = 'Home lab',
    String address = 'https://coolify.example.com/',
    String token = '1|fake-token',
  }) async {
    await tester.enterText(field('Name'), name);
    await tester.enterText(field('Server address'), address);
    await tester.enterText(field('API token'), token);
    await tapVisible(tester, 'Test and save');
  }

  testWidgets('saves the server after a successful test', (tester) async {
    await openForm(tester);

    await fillAndSubmit(tester, name: ' Home lab ', token: ' 1|fake-token\n');
    await tester.pumpAndSettle();

    expect(connection.calls, [
      (Uri.parse('https://coolify.example.com'), '1|fake-token'),
    ]);
    expect(vault.tokens.values, ['1|fake-token']);
    expect(find.text('Home lab'), findsOneWidget);
    expect(find.text('https://coolify.example.com'), findsOneWidget);
    expect(find.text('Connected to Coolify 4.1.0'), findsOneWidget);
    expect(find.text('Test and save'), findsNothing);
  });

  testWidgets('explains every missing field without testing', (tester) async {
    await openForm(tester);

    await tapVisible(tester, 'Test and save');
    await tester.pumpAndSettle();

    expect(find.text('Enter a name'), findsOneWidget);
    expect(find.text('Enter the server address'), findsOneWidget);
    expect(find.text('Enter the API token'), findsOneWidget);
    expect(connection.calls, isEmpty);
  });

  testWidgets('rejects a token that contains spaces', (tester) async {
    await openForm(tester);

    await fillAndSubmit(tester, token: '1|fake token');
    await tester.pumpAndSettle();

    expect(find.text('A token has no spaces or line breaks'), findsOneWidget);
    expect(connection.calls, isEmpty);
  });

  testWidgets('does not save when the test fails', (tester) async {
    connection.result = const ConnectionResult(ConnectionStatus.apiDisabled);
    await openForm(tester);

    await fillAndSubmit(tester);
    await tester.pumpAndSettle();

    expect(find.textContaining('API access is turned off'), findsOneWidget);
    expect(vault.tokens, isEmpty);
    expect(await database.select(database.servers).get(), isEmpty);
  });

  testWidgets('can save after a failed test, for a server that is offline', (
    tester,
  ) async {
    connection.result = const ConnectionResult(ConnectionStatus.unreachable);
    await openForm(tester);
    await fillAndSubmit(tester);
    await tester.pumpAndSettle();

    await tapVisible(tester, 'Save anyway');
    await tester.pumpAndSettle();

    expect(find.text('Home lab'), findsOneWidget);
    expect(vault.tokens.values, ['1|fake-token']);
    expect(connection.calls, hasLength(1));
  });

  testWidgets('drops an old test result when the form changes', (tester) async {
    connection.result = const ConnectionResult(ConnectionStatus.unreachable);
    await openForm(tester);
    await fillAndSubmit(tester);
    await tester.pumpAndSettle();

    await tester.enterText(field('API token'), '2|other-token');
    await tester.pumpAndSettle();

    expect(find.text('Save anyway'), findsNothing);
  });

  testWidgets('names the address a redirect leads to', (tester) async {
    connection.result = ConnectionResult(
      ConnectionStatus.redirected,
      redirectTarget: Uri.parse('https://new.example.com'),
    );
    await openForm(tester);

    await fillAndSubmit(tester);
    await tester.pumpAndSettle();

    expect(find.textContaining('https://new.example.com'), findsOneWidget);
  });

  testWidgets('warns that HTTP does not encrypt the token', (tester) async {
    await openForm(tester);
    final warning = find.textContaining('HTTP is not encrypted');

    await tester.enterText(field('Server address'), 'http://192.168.1.10');
    await tester.pump();
    expect(warning, findsOneWidget);

    await tester.enterText(field('Server address'), 'https://192.168.1.10');
    await tester.pump();
    expect(warning, findsNothing);
  });

  testWidgets('hides the token until asked', (tester) async {
    await openForm(tester);
    TextField token() => tester.widget<TextField>(
      find.descendant(of: field('API token'), matching: find.byType(TextField)),
    );

    expect(token().obscureText, isTrue);
    expect(token().enableSuggestions, isFalse);
    expect(token().autocorrect, isFalse);
    expect(token().enableIMEPersonalizedLearning, isFalse);

    await tester.tap(find.byTooltip('Show token'));
    await tester.pump();
    expect(token().obscureText, isFalse);
  });

  testWidgets('explains how to enable the API and which permissions to pick', (
    tester,
  ) async {
    await openForm(tester);

    await tester.tap(find.text('How to get a token'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Settings > Advanced'), findsOneWidget);
    expect(find.textContaining('read and deploy'), findsOneWidget);
  });

  testWidgets('blocks a second submit while the test runs', (tester) async {
    connection.gate = Completer();
    await openForm(tester);
    await fillAndSubmit(tester);
    await tester.pump();

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);

    connection.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Home lab'), findsOneWidget);
  });

  testWidgets('saves nothing when the user leaves during the test', (
    tester,
  ) async {
    connection.gate = Completer();
    await openForm(tester);
    await fillAndSubmit(tester);
    await tester.pump();

    await tester.pageBack();
    await tester.pumpAndSettle();
    connection.gate!.complete();
    await tester.pumpAndSettle();

    expect(vault.tokens, isEmpty);
    expect(find.text('No servers yet'), findsOneWidget);
  });

  testWidgets('keeps the form when the server cannot be saved', (tester) async {
    await openForm(tester);
    await database.customStatement('ALTER TABLE servers RENAME TO broken');

    await fillAndSubmit(tester);
    await tester.pumpAndSettle();

    expect(find.textContaining('could not be saved'), findsOneWidget);
    expect(find.text('Test and save'), findsOneWidget);
    expect(vault.tokens, isEmpty);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    connection.result = const ConnectionResult(ConnectionStatus.unreachable);
    await openForm(tester);

    await fillAndSubmit(tester, address: 'http://192.168.1.10:8000');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Save anyway'), findsOneWidget);
  });
}
