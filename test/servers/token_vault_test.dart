import 'package:dermaga/src/servers/token_vault.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SecureTokenVault vault;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    vault = const SecureTokenVault(FlutterSecureStorage());
  });

  test('keeps a separate token for each server', () async {
    await vault.write('a', 'token-a');
    await vault.write('b', 'token-b');

    expect(await vault.read('a'), 'token-a');
    expect(await vault.read('b'), 'token-b');
  });

  test('returns null when a server has no token', () async {
    expect(await vault.read('missing'), isNull);
  });

  test('deletes only the token of the given server', () async {
    await vault.write('a', 'token-a');
    await vault.write('b', 'token-b');

    await vault.delete('a');

    expect(await vault.read('a'), isNull);
    expect(await vault.read('b'), 'token-b');
  });
}
