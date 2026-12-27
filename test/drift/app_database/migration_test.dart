import 'package:dermaga/src/storage/app_database.dart';
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  const versions = GeneratedHelper.versions;
  for (final (i, from) in versions.indexed) {
    for (final to in versions.skip(i + 1)) {
      test('upgrades the schema from $from to $to', () async {
        final schema = await verifier.schemaAt(from);
        final database = AppDatabase(schema.newConnection());
        await verifier.migrateAndValidate(database, to);
        await database.close();
      });
    }
  }

  test('keeps the servers when upgrading from 1 to 2', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, old) => batch.insertAll(old.servers, [
        const v1.ServersData(
          id: 's1',
          name: 'Home lab',
          baseUrl: 'https://example.com',
          platform: 'coolify',
        ),
      ]),
      validateItems: (database) async {
        expect(await database.select(database.servers).get(), [
          const v2.ServersData(
            id: 's1',
            name: 'Home lab',
            baseUrl: 'https://example.com',
            platform: 'coolify',
          ),
        ]);
      },
    );
  });
}
