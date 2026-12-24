import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

/// Platform and model, sent when the device is registered for the account.
class DeviceDescription {
  const DeviceDescription({required this.platform, this.model});
  final String platform;
  final String? model;
}

abstract interface class DeviceDescriber {
  Future<DeviceDescription> describe();
}

class PlatformDeviceDescriber implements DeviceDescriber {
  const PlatformDeviceDescriber();

  @override
  Future<DeviceDescription> describe() async {
    final info = DeviceInfoPlugin();
    try {
      if (Platform.isAndroid) {
        final android = await info.androidInfo;
        return DeviceDescription(platform: 'ANDROID', model: '${android.manufacturer} ${android.model}');
      }
      if (Platform.isIOS) {
        final ios = await info.iosInfo;
        return DeviceDescription(platform: 'IOS', model: ios.utsname.machine);
      }
    } catch (_) {
      // Fall through to a generic description.
    }
    return DeviceDescription(platform: Platform.isIOS ? 'IOS' : 'ANDROID');
  }
}
