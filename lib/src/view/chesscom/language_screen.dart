import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:material_ui/material_ui.dart';

/// The languages of the app, by name, which groups the ones written in the same script.
final _locales = [...AppLocalizations.supportedLocales]
  ..sort((a, b) => localeName(a).toLowerCase().compareTo(localeName(b).toLowerCase()));

class const LanguageScreen({super.key}) extends ConsumerWidget {
  static Route<dynamic> buildRoute() => buildScreenRoute(screen: const LanguageScreen());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(generalPreferencesProvider.select((prefs) => prefs.locale));

    return PlatformScaffold(
      appBar: PlatformAppBar(title: Text(context.l10n.language)),
      body: ListView(
        children: [
          ChoicePicker<Locale?>(
            choices: [null, ..._locales],
            selectedItem: selected,
            titleBuilder: (locale) =>
                Text(locale == null ? context.l10n.appSameAsDevice : localeName(locale)),
            onSelectedItemChanged: ref.read(generalPreferencesProvider.notifier).setLocale,
          ),
        ],
      ),
    );
  }
}
