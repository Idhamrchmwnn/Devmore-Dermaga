import 'package:dermaga/src/auth/device_auth.dart';

class FakeDeviceAuth implements DeviceAuth {
  DeviceAuthResult result = DeviceAuthResult.confirmed;

  final List<DeviceAuthPrompt> prompts = [];

  @override
  Future<DeviceAuthResult> authenticate(DeviceAuthPrompt prompt) async {
    prompts.add(prompt);
    return result;
  }
}
