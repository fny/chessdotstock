import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/styles/night_shift.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_search_bar.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:material_ui/material_ui.dart';

/// The languages of the app, by name, which groups the ones written in the same script.
final _locales = [...AppLocalizations.supportedLocales]
  ..sort((a, b) => localeName(a).toLowerCase().compareTo(localeName(b).toLowerCase()));

/// The English names of the languages, by language code: the search finds a language by them too.
const _englishNames = {
  'af': 'Afrikaans',
  'ar': 'Arabic',
  'az': 'Azerbaijani',
  'be': 'Belarusian',
  'bg': 'Bulgarian',
  'bn': 'Bengali',
  'bs': 'Bosnian',
  'ca': 'Catalan, Valencian',
  'cs': 'Czech',
  'da': 'Danish',
  'de': 'German',
  'el': 'Greek',
  'en': 'English',
  'eo': 'Esperanto',
  'es': 'Spanish',
  'et': 'Estonian',
  'eu': 'Basque',
  'fa': 'Persian, Farsi',
  'fi': 'Finnish',
  'fr': 'French',
  'gl': 'Galician',
  'gsw': 'Swiss German',
  'he': 'Hebrew',
  'hi': 'Hindi',
  'hr': 'Croatian',
  'hu': 'Hungarian',
  'hy': 'Armenian',
  'id': 'Indonesian',
  'it': 'Italian',
  'ja': 'Japanese',
  'kk': 'Kazakh',
  'ko': 'Korean',
  'lt': 'Lithuanian',
  'lv': 'Latvian',
  'mk': 'Macedonian',
  'nb': 'Norwegian',
  'nl': 'Dutch',
  'pl': 'Polish',
  'pt': 'Portuguese',
  'ro': 'Romanian',
  'ru': 'Russian',
  'sk': 'Slovak',
  'sl': 'Slovenian',
  'sq': 'Albanian',
  'sr': 'Serbian',
  'sv': 'Swedish',
  'tr': 'Turkish',
  'uk': 'Ukrainian',
  'uz': 'Uzbek',
  'vi': 'Vietnamese',
  'zh': 'Chinese',
};

class const LanguageScreen({super.key}) extends ConsumerStatefulWidget {
  static Route<dynamic> buildRoute() => buildScreenRoute(screen: const LanguageScreen());

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState() extends ConsumerState<LanguageScreen> {
  final _controller = TextEditingController();

  /// What the user looks for, in lower case.
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(generalPreferencesProvider.select((prefs) => prefs.locale));
    final sameAsDevice = context.l10n.appSameAsDevice;
    // By the name of the language, in this language or in English, or by its code ("de", "pt-BR").
    final choices = <Locale?>[
      if (sameAsDevice.toLowerCase().contains(_query)) null,
      for (final locale in _locales)
        if (localeName(locale).toLowerCase().contains(_query) ||
            locale.toLanguageTag().toLowerCase().startsWith(_query) ||
            (_englishNames[locale.languageCode]?.toLowerCase().contains(_query) ?? false))
          locale,
    ];

    return Theme(
      data: NightShift.themeOf(context),
      child: Builder(
        builder: (context) => PlatformScaffold(
          appBar: PlatformAppBar(title: Text(context.l10n.language)),
          body: ListView(
            keyboardDismissBehavior: .onDrag,
            children: [
              Padding(
                padding: Styles.horizontalBodyPadding.add(const EdgeInsets.only(top: 8.0)),
                child: PlatformSearchBar(
                  controller: _controller,
                  hintText: context.l10n.search,
                  onChanged: (term) => setState(() => _query = term.trim().toLowerCase()),
                  onClear: () => setState(() => _query = ''),
                ),
              ),
              if (choices.isNotEmpty)
                ChoicePicker<Locale?>(
                  choices: choices,
                  selectedItem: selected,
                  titleBuilder: (locale) =>
                      Text(locale == null ? sameAsDevice : localeName(locale)),
                  onSelectedItemChanged: ref.read(generalPreferencesProvider.notifier).setLocale,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
