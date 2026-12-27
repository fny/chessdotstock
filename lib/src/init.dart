import 'dart:async';
import 'dart:convert';

import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/utils/chessboard.dart';
import 'package:logging/logging.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pub_semver/pub_semver.dart';

final _logger = Logger('Init');

/// Write the preferences that depend on the first app launch, and return whether this is the first
/// launch.
///
/// This must complete before the app reads any preferences: the preference providers read the
/// stored values once when they are built, so a later write would not be picked up.
Future<bool> initializePreferences() async {
  final prefs = LichessBinding.instance.sharedPreferences;
  final isFirstRun = prefs.getBool('first_run') ?? true;

  try {
    if (!isFirstRun && prefs.getString(PrefCategory.board.storageKey) == null) {
      final boardPrefs = BoardPrefs.defaults.copyWith(dimInDarkMode: false);
      await prefs.setString(PrefCategory.board.storageKey, jsonEncode(boardPrefs.toJson()));
    }
  } catch (e, st) {
    _logger.severe('Error during preferences initialization:', e, st);
  }

  return isFirstRun;
}

/// Records that this version of the app was launched.
Future<void> initializeApp() async {
  final prefs = LichessBinding.instance.sharedPreferences;

  try {
    final pInfo = await PackageInfo.fromPlatform();
    final appVersion = Version.parse(pInfo.version);
    final installedVersion = prefs.getString('installed_version');

    if (installedVersion == null || Version.parse(installedVersion) != appVersion) {
      prefs.setString('installed_version', appVersion.canonicalizedVersion);
    }
  } catch (e, st) {
    _logger.severe('Error during app initialization:', e, st);
  } finally {
    await prefs.setBool('first_run', false);
  }
}

Future<void> preloadPieceImages() async {
  final prefs = LichessBinding.instance.sharedPreferences;
  final storedPrefs = prefs.getString(PrefCategory.board.storageKey);
  BoardPrefs boardPrefs = BoardPrefs.defaults;
  if (storedPrefs != null) {
    try {
      boardPrefs = BoardPrefs.fromJson(jsonDecode(storedPrefs) as Map<String, dynamic>);
    } catch (e, st) {
      _logger.warning('Failed to decode board preferences:', e, st);
    }
  }

  await precachePieceImages(boardPrefs.pieceSet);
}
