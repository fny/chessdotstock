import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/theme.dart';
import 'package:material_ui/material_ui.dart';

part 'general_preferences.freezed.dart';
part 'general_preferences.g.dart';

final generalPreferencesProvider = NotifierProvider<GeneralPreferencesNotifier, GeneralPrefs>(
  GeneralPreferencesNotifier.new,
  name: 'GeneralPreferencesProvider',
);

class GeneralPreferencesNotifier()
    extends Notifier<GeneralPrefs>
    with PreferencesStorage<GeneralPrefs> {
  @override
  @protected
  final prefCategory = PrefCategory.general;

  @override
  @protected
  GeneralPrefs get defaults => GeneralPrefs.defaults;

  @override
  GeneralPrefs fromJson(Map<String, dynamic> json) => GeneralPrefs.fromJson(json);

  @override
  GeneralPrefs build() {
    return fetch();
  }

  Future<void> setBackgroundThemeMode(BackgroundThemeMode themeMode) {
    return save(state.copyWith(themeMode: themeMode));
  }

  Future<void> toggleSoundEnabled() {
    return save(state.copyWith(isSoundEnabled: !state.isSoundEnabled));
  }

  Future<void> setSoundTheme(SoundTheme soundTheme) {
    return save(state.copyWith(soundTheme: soundTheme));
  }

  Future<void> setMasterVolume(double volume) {
    return save(state.copyWith(masterVolume: volume));
  }

  /// Sets the language of the app, or follows the device if it is null.
  Future<void> setLocale(Locale? locale) {
    return save(state.copyWith(locale: locale));
  }

  Future<void> setBackground(BackgroundColor? backgroundColor) {
    return save(
      state.copyWith(backgroundColor: backgroundColor != null ? (backgroundColor, true) : null),
    );
  }
}

@Freezed(fromJson: true, toJson: true)
sealed class const GeneralPrefs._() with _$GeneralPrefs implements Serializable {
  @Assert('masterVolume >= 0 && masterVolume <= 1')
  const factory({
    @JsonKey(unknownEnumValue: BackgroundThemeMode.system, defaultValue: BackgroundThemeMode.system)
    required BackgroundThemeMode themeMode,
    required bool isSoundEnabled,
    @JsonKey(unknownEnumValue: SoundTheme.standard) required SoundTheme soundTheme,
    @JsonKey(defaultValue: 0.8) required double masterVolume,

    /// Background color theme (boolean value is not used)
    (BackgroundColor, bool)? backgroundColor,

    /// The language of the app, or null for the one of the device.
    @LocaleConverter() Locale? locale,
  }) = _GeneralPrefs;

  static const defaults = GeneralPrefs(
    themeMode: BackgroundThemeMode.system,
    isSoundEnabled: true,
    soundTheme: SoundTheme.standard,
    masterVolume: 0.8,
  );

  factory fromJson(Map<String, dynamic> json) {
    return _$GeneralPrefsFromJson(json);
  }

  bool get isForcedDarkMode => backgroundColor != null;
}

/// Stores a [Locale] as its language and country, such as `pt_BR`.
///
/// A language that the app does not have is read as null, for it to follow the device.
class const LocaleConverter() implements JsonConverter<Locale?, String?> {
  @override
  Locale? fromJson(String? json) =>
      AppLocalizations.supportedLocales.where((locale) => locale.toString() == json).firstOrNull;

  @override
  String? toJson(Locale? locale) => locale?.toString();
}

/// Describes the background theme of the app.
enum BackgroundThemeMode() {
  /// Use either the light or dark theme based on what the user has selected in
  /// the system settings.
  system,

  /// Always use the light mode regardless of system preference.
  light,

  /// Always use the dark mode (if available) regardless of system preference.
  dark,

  /// Pure black for amoled screens.
  amoled;

  String title(AppLocalizations l10n) {
    switch (this) {
      case BackgroundThemeMode.system:
        return l10n.deviceTheme;
      case BackgroundThemeMode.dark:
        return l10n.dark;
      case BackgroundThemeMode.light:
        return l10n.light;
      case BackgroundThemeMode.amoled:
        return l10n.mobileAmoledBlack;
    }
  }
}

enum SoundTheme(final String label) {
  standard('Standard'),
  piano('Piano'),
  nes('NES'),
  sfx('SFX'),
  futuristic('Futuristic'),
  lisp('Lisp'),
}

enum BackgroundColor(final Color color, final String _label) {
  blue(Color(0xff435665), 'Blue'),
  indigo(Color(0xff42455c), 'Indigo'),
  green(Color(0xff344d3c), 'Green'),
  brown(Color(0xff4a3d3f), 'Brown'),
  gold(Color(0xff675139), 'Gold'),
  red(Color(0xff5f353b), 'Red'),
  purple(Color(0xff624865), 'Purple'),
  lime(Color(0xff4f5530), 'Lime'),
  sepia(Color(0xff5f5d57), 'Sepia');

  String get label => _label;

  /// The base theme for the background color.
  ///
  /// On iOS, the primary color is the iOS accent one, see [makeIOSAccentColorScheme].
  ThemeData get baseTheme {
    final isIOS = defaultTargetPlatform == TargetPlatform.iOS;
    return ThemeData.from(
      colorScheme: isIOS
          ? makeIOSAccentColorScheme(seedColor: color, brightness: .dark)
          : ColorScheme.fromSeed(seedColor: color, brightness: .dark),
      textTheme: isIOS ? kCupertinoDefaultTextTheme : null,
    );
  }

  /// Darker version of the color by 30%.
  Color get darker => Color.lerp(color, Colors.black, 0.3)!;
}
