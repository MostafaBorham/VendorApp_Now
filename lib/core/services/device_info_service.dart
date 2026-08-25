import 'dart:io' show Platform;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

class DeviceInfo {
  const DeviceInfo({required this.platform, required this.deviceName});

  final String platform;
  final String deviceName;
}

class DeviceInfoService {
  DeviceInfoService({DeviceInfoPlugin? plugin})
    : _plugin = plugin ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _plugin;

  Future<DeviceInfo> resolve() async {
    try {
      if (kIsWeb) {
        final info = await _plugin.webBrowserInfo;
        final browser = info.browserName.name;
        final vendor = info.vendor ?? '';
        final version =
            info.userAgent?.substring(
              0,
              40.clamp(0, info.userAgent?.length ?? 0),
            ) ??
            '';
        return DeviceInfo(
          platform: 'web',
          deviceName: vendor.isNotEmpty
              ? '$vendor $browser'
              : '$browser $version'.trim(),
        );
      }
      if (Platform.isAndroid) {
        final info = await _plugin.androidInfo;
        final model = info.model;
        final brand = info.brand;
        final manufacturer = info.manufacturer;
        final name = <String>[
          if (manufacturer.isNotEmpty) manufacturer,
          if (brand.isNotEmpty && brand != manufacturer) brand,
          if (model.isNotEmpty) model,
        ].join(' ').trim();
        return DeviceInfo(
          platform: 'android',
          deviceName: name.isEmpty ? 'Android Device' : name,
        );
      }
      if (Platform.isIOS) {
        final info = await _plugin.iosInfo;
        final name = info.name;
        final system = info.systemVersion;
        return DeviceInfo(
          platform: 'ios',
          deviceName: [
            name,
            system,
          ].where((s) => s.isNotEmpty).join(' ').trim(),
        );
      }
      if (Platform.isMacOS) {
        final info = await _plugin.macOsInfo;
        return DeviceInfo(platform: 'macos', deviceName: info.computerName);
      }
      if (Platform.isWindows) {
        final info = await _plugin.windowsInfo;
        return DeviceInfo(platform: 'windows', deviceName: info.computerName);
      }
      if (Platform.isLinux) {
        final info = await _plugin.linuxInfo;
        return DeviceInfo(platform: 'linux', deviceName: info.prettyName);
      }
    } catch (_) {
      // Fall-through to default below.
    }
    return const DeviceInfo(platform: 'unknown', deviceName: 'Unknown Device');
  }
}
