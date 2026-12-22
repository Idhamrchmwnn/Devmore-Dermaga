import 'package:dermaga/src/servers/server_address.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const accepted = {
    'https://coolify.example.com': 'https://coolify.example.com',
    '  https://coolify.example.com/  ': 'https://coolify.example.com',
    'http://192.168.1.10:8000': 'http://192.168.1.10:8000',
    'http://100.64.0.5:8000/login?next=x#top': 'http://100.64.0.5:8000',
    'HTTPS://Coolify.Example.com:443': 'https://coolify.example.com',
    'http://server:8000': 'http://server:8000',
    'http://[fd00::1]:8000/': 'http://[fd00::1]:8000',
  };
  accepted.forEach((input, expected) {
    test('reads "$input" as $expected', () {
      final address = ServerAddress.parse(input);

      expect(address.error, isNull);
      expect(address.uri.toString(), expected);
    });
  });

  const rejected = {
    '': ServerAddressError.missing,
    '   ': ServerAddressError.missing,
    'coolify.example.com': ServerAddressError.unsupportedScheme,
    '192.168.1.10:8000': ServerAddressError.unsupportedScheme,
    'ftp://example.com': ServerAddressError.unsupportedScheme,
    'https://': ServerAddressError.invalid,
    'https://my server': ServerAddressError.invalid,
    'http://example.com:99999': ServerAddressError.invalid,
    'http://example.com:port': ServerAddressError.invalid,
    'https://user:password@example.com': ServerAddressError.credentials,
  };
  rejected.forEach((input, expected) {
    test('rejects "$input" as ${expected.name}', () {
      final address = ServerAddress.parse(input);

      expect(address.error, expected);
      expect(address.uri, isNull);
    });
  });
}
