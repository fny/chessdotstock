import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The binding instance used in tests.
TestLichessBinding get testBinding => LichessBinding.instance as TestLichessBinding;

/// Lichess binding for testing.
class TestLichessBinding() extends LichessBinding {
  /// Initialize the binding if necessary, and ensure it is a [TestLichessBinding].
  ///
  /// If there is an existing binding but it is not a [TestLichessBinding],
  /// this method throws an error.
  ///
  /// Also initializes the Flutter binding, which the app widely assumes to exist: an
  /// [AppLifecycleListener] alone — the connectivity notifier and the socket pool both build one —
  /// throws without it.
  factory ensureInitialized() {
    TestWidgetsFlutterBinding.ensureInitialized();
    return LichessBinding.ensureInitialized(() => TestLichessBinding());
  }

  /// Set the initial values for shared preferences.
  Future<void> setInitialSharedPreferencesValues(Map<String, Object> values) async {
    for (final entry in values.entries) {
      if (entry.value is String) {
        await sharedPreferences.setString(entry.key, entry.value as String);
      } else if (entry.value is bool) {
        await sharedPreferences.setBool(entry.key, entry.value as bool);
      } else if (entry.value is double) {
        await sharedPreferences.setDouble(entry.key, entry.value as double);
      } else if (entry.value is int) {
        await sharedPreferences.setInt(entry.key, entry.value as int);
      } else if (entry.value is List<String>) {
        await sharedPreferences.setStringList(entry.key, entry.value as List<String>);
      } else {
        throw ArgumentError.value(
          entry.value,
          'values',
          'Unsupported value type: ${entry.value.runtimeType}',
        );
      }
    }
  }

  FakeSharedPreferences? _sharedPreferences;

  @override
  FakeSharedPreferences get sharedPreferences {
    return _sharedPreferences ??= FakeSharedPreferences();
  }

  /// Replaces the shared preferences fake, to test how a slow write behaves.
  ///
  /// Must be called before anything reads [sharedPreferences]. Reset by [reset].
  set sharedPreferences(FakeSharedPreferences prefs) {
    _sharedPreferences = prefs;
  }

  /// Reset the binding instance.
  ///
  /// Should be called using [addTearDown] in tests.
  void reset() {
    _sharedPreferences = null;
  }
}

class FakeSharedPreferences() implements SharedPreferencesWithCache {
  final Map<String, dynamic> _values = {};

  @override
  Future<bool> remove(String key) async {
    _values.remove(key);
    return true;
  }

  @override
  Future<void> clear({Set<String>? allowList}) async {
    _values.clear();
  }

  @override
  bool containsKey(String key) {
    return _values.containsKey(key);
  }

  @override
  String? getString(String key) {
    return _values[key] as String?;
  }

  @override
  bool? getBool(String key) {
    return _values[key] as bool?;
  }

  @override
  double? getDouble(String key) {
    return _values[key] as double?;
  }

  @override
  int? getInt(String key) {
    return _values[key] as int?;
  }

  @override
  List<String>? getStringList(String key) {
    return _values[key] as List<String>?;
  }

  @override
  Future<bool> setString(String key, String value) async {
    _values[key] = value;
    return true;
  }

  @override
  Future<void> setBool(String key, bool value) {
    _values[key] = value;
    return Future.value();
  }

  @override
  Future<void> setDouble(String key, double value) {
    _values[key] = value;
    return Future.value();
  }

  @override
  Future<void> setInt(String key, int value) {
    _values[key] = value;
    return Future.value();
  }

  @override
  Future<void> setStringList(String key, List<String> value) {
    _values[key] = value;
    return Future.value();
  }

  @override
  Object? get(String key) {
    return _values[key];
  }

  @override
  Set<String> get keys => _values.keys.toSet();

  @override
  Future<void> reloadCache() {
    return Future.value();
  }
}
