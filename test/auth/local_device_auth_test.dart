import 'package:dermaga/src/auth/device_auth.dart';
import 'package:dermaga/src/auth/local_device_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

class _FakeLocalAuthentication implements LocalAuthentication {
  _FakeLocalAuthentication(this.answer);

  final bool Function() answer;
  String? reason;
  Iterable<AuthMessages>? messages;
  bool? biometricOnly;

  @override
  Future<bool> authenticate({
    required String localizedReason,
    Iterable<AuthMessages> authMessages = const [],
    bool biometricOnly = false,
    bool sensitiveTransaction = true,
    bool persistAcrossBackgrounding = false,
  }) async {
    reason = localizedReason;
    messages = authMessages;
    this.biometricOnly = biometricOnly;
    return answer();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  const prompt = DeviceAuthPrompt(
    title: 'Confirm it is you',
    hint: 'Use your screen lock',
    reason: 'Deploy blog on Home lab',
    cancelLabel: 'Cancel',
  );

  Future<DeviceAuthResult> authenticate(bool Function() answer) =>
      LocalDeviceAuth(_FakeLocalAuthentication(answer)).authenticate(prompt);

  test('shows the translated texts and accepts the screen lock', () async {
    final plugin = _FakeLocalAuthentication(() => true);

    expect(
      await LocalDeviceAuth(plugin).authenticate(prompt),
      DeviceAuthResult.confirmed,
    );
    expect(plugin.reason, 'Deploy blog on Home lab');
    expect(plugin.messages, const [
      AndroidAuthMessages(
        signInTitle: 'Confirm it is you',
        signInHint: 'Use your screen lock',
        cancelButton: 'Cancel',
      ),
    ]);
    expect(plugin.biometricOnly, isFalse);
  });

  test('does not confirm a failed attempt', () async {
    expect(await authenticate(() => false), DeviceAuthResult.failed);
  });

  const results = {
    LocalAuthExceptionCode.userCanceled: DeviceAuthResult.cancelled,
    LocalAuthExceptionCode.systemCanceled: DeviceAuthResult.cancelled,
    LocalAuthExceptionCode.timeout: DeviceAuthResult.cancelled,
    LocalAuthExceptionCode.noCredentialsSet: DeviceAuthResult.notSetUp,
    LocalAuthExceptionCode.noBiometricsEnrolled: DeviceAuthResult.notSetUp,
    LocalAuthExceptionCode.noBiometricHardware: DeviceAuthResult.notSetUp,
    LocalAuthExceptionCode.temporaryLockout: DeviceAuthResult.lockedOut,
    LocalAuthExceptionCode.biometricLockout: DeviceAuthResult.lockedOut,
  };
  for (final code in LocalAuthExceptionCode.values) {
    final expected = results[code] ?? DeviceAuthResult.failed;
    test('reports ${code.name} as ${expected.name}', () async {
      expect(
        await authenticate(() => throw LocalAuthException(code: code)),
        expected,
      );
    });
  }

  test('never confirms when the plugin itself breaks', () async {
    expect(
      await authenticate(() => throw PlatformException(code: 'channel-error')),
      DeviceAuthResult.failed,
    );
  });
}
