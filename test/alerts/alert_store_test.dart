import 'package:dermaga/src/alerts/alert_store.dart';
import 'package:dermaga/src/servers/server.dart';
import 'package:dermaga/src/servers/server_repository.dart';
import 'package:dermaga/src/storage/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_token_vault.dart';
import '../support/memory_database.dart';

void main() {
  late AppDatabase database;
  late AlertStore store;

  setUp(() {
    database = memoryDatabase();
    store = AlertStore(database);
  });

  tearDown(() => database.close());

  test('tells an app without failures from one never checked', () async {
    await store.saveKnownFailures('s1', 'a1', {});

    expect(await store.knownFailures('s1', 'a1'), isEmpty);
    expect(await store.knownFailures('s1', 'a2'), isNull);
    expect(await store.knownFailures('s2', 'a1'), isNull);
  });

  test('replaces the known failures of an app', () async {
    await store.saveKnownFailures('s1', 'a1', {'d1', 'd2'});
    await store.saveKnownFailures('s1', 'a1', {'d2', 'd3'});

    expect(await store.knownFailures('s1', 'a1'), {'d2', 'd3'});
  });

  test('keeps the last complete check when a later one fails', () async {
    final time = DateTime(2026, 1, 2, 3, 4);
    await store.saveCompleted('s1', time);
    await store.saveFailed('s1');

    final check = (await store.checks())['s1']!;
    expect(check.completedAt, time);
    expect(check.failed, isTrue);

    await store.saveCompleted('s1', time);
    expect((await store.checks())['s1']!.failed, isFalse);
  });

  test('forgets everything when cleared', () async {
    await store.saveKnownFailures('s1', 'a1', {'d1'});
    await store.saveCompleted('s1', DateTime(2026));

    await store.clear();

    expect(await store.knownFailures('s1', 'a1'), isNull);
    expect(await store.checks(), isEmpty);
  });

  test('removing a server also removes what its checks saved', () async {
    final repository = ServerRepository(database, FakeTokenVault());
    final server = await repository.add(
      name: 'Home lab',
      baseUrl: Uri.parse('https://example.com'),
      platform: ServerPlatform.coolify,
      token: 'fake-token',
    );
    for (final id in [server.id, 'other']) {
      await store.saveKnownFailures(id, 'a1', {'d1'});
      await store.saveCompleted(id, DateTime(2026));
    }

    await repository.remove(server.id);

    expect(await store.knownFailures(server.id, 'a1'), isNull);
    expect((await store.checks()).keys, ['other']);
  });
}
