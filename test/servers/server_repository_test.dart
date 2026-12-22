import 'package:dermaga/src/servers/server.dart';
import 'package:dermaga/src/servers/server_repository.dart';
import 'package:dermaga/src/storage/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_token_vault.dart';
import '../support/memory_database.dart';

void main() {
  late AppDatabase database;
  late FakeTokenVault vault;
  late ServerRepository repository;

  setUp(() {
    database = memoryDatabase();
    vault = FakeTokenVault();
    repository = ServerRepository(database, vault);
  });

  tearDown(() => database.close());

  Future<Server> addServer({
    String name = 'Home lab',
    String url = 'http://192.168.1.10:8000',
    String token = 'fake-token',
  }) => repository.add(
    name: name,
    baseUrl: Uri.parse(url),
    platform: ServerPlatform.coolify,
    token: token,
  );

  test('stores a server and its token', () async {
    final server = await addServer();

    expect(await repository.watchAll().first, [server]);
    expect(server.name, 'Home lab');
    expect(server.baseUrl, Uri.parse('http://192.168.1.10:8000'));
    expect(server.platform, ServerPlatform.coolify);
    expect(await repository.readToken(server.id), 'fake-token');
  });

  test('never writes the token to the database', () async {
    await addServer(token: 'fake-secret-token');

    final rows = await database.customSelect('SELECT * FROM servers').get();

    expect(rows, hasLength(1));
    expect(rows.single.data.toString(), isNot(contains('fake-secret-token')));
  });

  test('gives servers with the same details different ids', () async {
    final first = await addServer(token: 'one');
    final second = await addServer(token: 'two');

    expect(first.id, isNot(second.id));
    expect(await repository.readToken(first.id), 'one');
    expect(await repository.readToken(second.id), 'two');
  });

  test('lists servers by name, ignoring case', () async {
    await addServer(name: 'beta');
    await addServer(name: 'Gamma');
    await addServer(name: 'Alpha');

    final servers = await repository.watchAll().first;

    expect(servers.map((server) => server.name), ['Alpha', 'beta', 'Gamma']);
  });

  test('notifies listeners when a server is added', () async {
    final counts = repository.watchAll().map((servers) => servers.length);
    final expectation = expectLater(counts, emitsInOrder([0, 1]));
    await pumpEventQueue();

    await addServer();

    await expectation;
  });

  test('removes a server together with its token', () async {
    final removed = await addServer(name: 'Old');
    final kept = await addServer(name: 'New');

    await repository.remove(removed.id);

    expect(await repository.watchAll().first, [kept]);
    expect(vault.tokens.keys, [kept.id]);
  });

  test('keeps the server listed when its token cannot be deleted', () async {
    final server = await addServer();
    vault.deleteError = StateError('keystore unavailable');

    await expectLater(repository.remove(server.id), throwsStateError);

    expect(await repository.watchAll().first, [server]);
  });

  test('leaves no token behind when the server cannot be saved', () async {
    await database.customStatement('DROP TABLE servers');

    await expectLater(addServer(), throwsA(anything));

    expect(vault.tokens, isEmpty);
  });

  test('rejects a URL that contains credentials', () async {
    await expectLater(
      addServer(url: 'https://user:password@example.com'),
      throwsArgumentError,
    );

    expect(await repository.watchAll().first, isEmpty);
    expect(vault.tokens, isEmpty);
  });
}
