import 'dart:async';
import 'dart:io' show Directory;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/utils/string.dart';
import 'package:lichess_mobile/src/utils/system.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart' show getApplicationSupportDirectory;

typedef PreloadedData = ({
  PackageInfo packageInfo,
  BaseDeviceInfo deviceInfo,
  String sri,
  int engineMaxMemoryInMb,
  Directory? appSupportDirectory,
});

/// A provider that preloads various data needed throughout the app.
final preloadedDataProvider = FutureProvider<PreloadedData>((Ref ref) async {
  final (pInfo, deviceInfo, sri, physicalMemory, appSupportDirectory) = await (
    PackageInfo.fromPlatform(),
    DeviceInfoPlugin().deviceInfo,
    _readOrCreateSri(),
    System.instance.getTotalRam(),
    _getDirectoryOrNull(getApplicationSupportDirectory),
  ).wait;

  return (
    packageInfo: pInfo,
    deviceInfo: deviceInfo,
    sri: sri,
    engineMaxMemoryInMb: engineMaxMemoryFor(physicalMemory ?? 256),
    appSupportDirectory: appSupportDirectory,
  );
}, name: 'PreloadedDataProvider');

/// Reads the stored socket random identifier, generating and persisting a new one if none exists
/// yet.
Future<String> _readOrCreateSri() async {
  final prefs = LichessBinding.instance.sharedPreferences;
  final storedSri = prefs.getString(kSRIStorageKey);
  if (storedSri != null) return storedSri;
  final newSri = genRandomString(12);
  await prefs.setString(kSRIStorageKey, newSri);
  return newSri;
}

/// Runs [getDirectory], returning `null` instead of throwing if it fails.
Future<Directory?> _getDirectoryOrNull(Future<Directory> Function() getDirectory) async {
  try {
    return await getDirectory();
  } catch (_) {
    return null;
  }
}
