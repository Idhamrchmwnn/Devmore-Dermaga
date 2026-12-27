import 'package:dermaga/src/storage/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test('a connection waits while another one is writing', () {
    final database = sqlite3.openInMemory();
    addTearDown(database.close);

    waitForOtherConnections(database);

    final timeout = database.select('PRAGMA busy_timeout').single;
    expect(timeout.values.single, greaterThanOrEqualTo(1000));
  });
}
