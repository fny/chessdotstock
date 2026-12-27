import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/init.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';

import 'binding.dart';

BoardPrefs? _storedBoardPrefs() {
  final stored = testBinding.sharedPreferences.getString(PrefCategory.board.storageKey);
  return stored != null ? BoardPrefs.fromJson(jsonDecode(stored) as Map<String, dynamic>) : null;
}

void main() {
  TestLichessBinding.ensureInitialized();

  setUp(() {
    addTearDown(testBinding.reset);
  });

  group('initializePreferences', () {
    test('keeps the default board theme on first run', () async {
      final isFirstRun = await initializePreferences();

      expect(isFirstRun, isTrue);
      expect(_storedBoardPrefs(), isNull);
    });

    test('turns off board dimming for existing installs without board preferences', () async {
      await testBinding.setInitialSharedPreferencesValues({'first_run': false});

      final isFirstRun = await initializePreferences();

      expect(isFirstRun, isFalse);
      expect(_storedBoardPrefs()?.dimInDarkMode, isFalse);
    });

    test('leaves the stored board preferences of existing installs untouched', () async {
      final stored = jsonEncode(BoardPrefs.defaults.copyWith(boardTheme: BoardTheme.blue).toJson());
      await testBinding.setInitialSharedPreferencesValues({
        'first_run': false,
        PrefCategory.board.storageKey: stored,
      });

      final isFirstRun = await initializePreferences();

      expect(isFirstRun, isFalse);
      expect(testBinding.sharedPreferences.getString(PrefCategory.board.storageKey), stored);
    });
  });
}
