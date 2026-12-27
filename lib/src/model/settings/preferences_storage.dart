import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:logging/logging.dart';

final _logger = Logger('PreferencesStorage');

abstract class Serializable() {
  Map<String, dynamic> toJson();
}

/// A preference category with its storage key
enum PrefCategory(final String storageKey) {
  general('preferences.general'),
  board('preferences.board'),
  analysis('preferences.analysis'),
  openingExplorer('preferences.opening_explorer.**anon**'),
  engineEvaluation('preferences.engineEvaluation'),
  pieceNotation('preferences.account'),
  chessCom('preferences.chessCom'),
  precompute('preferences.precompute'),
}

/// A [Notifier] mixin to provide a way to store and retrieve preferences.
mixin PreferencesStorage<T extends Serializable> on Notifier<T> {
  T fromJson(Map<String, dynamic> json);
  T get defaults;

  PrefCategory get prefCategory;

  Future<void> save(T value) async {
    await LichessBinding.instance.sharedPreferences.setString(
      prefCategory.storageKey,
      jsonEncode(value.toJson()),
    );

    if (!ref.mounted) return;

    state = value;
  }

  T fetch() {
    final stored = LichessBinding.instance.sharedPreferences.getString(prefCategory.storageKey);
    if (stored == null) {
      return defaults;
    }
    try {
      return fromJson(jsonDecode(stored) as Map<String, dynamic>);
    } catch (e, st) {
      _logger.warning('Failed to decode $prefCategory preferences:', e, st);
      return defaults;
    }
  }
}
