import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_preferences.dart';
import 'package:lichess_mobile/src/model/chesscom/precompute_preferences.dart';
import 'package:lichess_mobile/src/model/chesscom/stored_analyses.dart';
import 'package:lichess_mobile/src/model/common/preloaded_data.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/service/local_analysis_service.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/chesscom/board_settings_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/language_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/precompute_settings_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/switch_player_sheet.dart';
import 'package:lichess_mobile/src/view/settings/engine_settings_screen.dart';
import 'package:lichess_mobile/src/view/settings/sound_settings_screen.dart';
import 'package:lichess_mobile/src/view/settings/theme_settings_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

const _kSourceUrl = 'https://github.com/fny/chessdotstock';

class const AppSettingsScreen({super.key}) extends ConsumerWidget {
  static Route<dynamic> buildRoute() => buildScreenRoute(screen: const AppSettingsScreen());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final username = ref.watch(chessComPreferencesProvider.select((prefs) => prefs.player));
    final strength = ref.watch(precomputePreferencesProvider.select((prefs) => prefs.strength));
    final engine = ref.watch(
      engineEvaluationPreferencesProvider.select((prefs) => prefs.enginePref),
    );
    final analysisCount = ref.watch(storedAnalysesProvider).value?.length ?? 0;
    final version = ref.watch(preloadedDataProvider).value?.packageInfo.version;

    return PlatformScaffold(
      appBar: PlatformAppBar(title: Text(context.l10n.settingsSettings)),
      body: ListView(
        children: [
          if (username != null)
            ListSection(
              hasLeading: true,
              children: [
                SettingsListTile(
                  icon: const Icon(Icons.person_search_outlined),
                  settingsLabel: const Text('Switch player'),
                  settingsValue: username,
                  onTap: () => showSwitchPlayerSheet(context, ref),
                ),
              ],
            ),
          ListSection(
            header: const SettingsSectionTitle('Analysis'),
            hasLeading: true,
            children: [
              SettingsListTile(
                icon: const Icon(Icons.insights_outlined),
                settingsLabel: const Text('Analysis Level'),
                settingsValue: strength.label,
                onTap: () => Navigator.of(context).push(PrecomputeSettingsScreen.buildRoute()),
              ),
              SettingsListTile(
                icon: const Icon(Icons.memory_outlined),
                settingsLabel: const Text('Analysis board engine'),
                settingsValue: engine.shortLabel,
                onTap: () => Navigator.of(context).push(EngineSettingsScreen.buildRoute()),
              ),
            ],
          ),
          ListSection(
            header: const SettingsSectionTitle('Appearance'),
            hasLeading: true,
            children: [
              ListTile(
                leading: const Icon(Icons.grid_on_outlined),
                title: Text(context.l10n.mobileBoardSettings),
                onTap: () => Navigator.of(context).push(AnalysisBoardSettingsScreen.buildRoute()),
              ),
              ListTile(
                leading: const Icon(Icons.palette_outlined),
                title: Text(context.l10n.mobileTheme),
                onTap: () => Navigator.of(context).push(ThemeSettingsScreen.buildRoute()),
              ),
              SettingsListTile(
                icon: const Icon(Icons.language_outlined),
                settingsLabel: Text(context.l10n.language),
                settingsValue: localeName(Localizations.localeOf(context)),
                onTap: () => Navigator.of(context).push(LanguageScreen.buildRoute()),
              ),
              ListTile(
                leading: const Icon(Icons.volume_up_outlined),
                title: Text(context.l10n.sound),
                onTap: () => Navigator.of(context).push(SoundSettingsScreen.buildRoute()),
              ),
            ],
          ),
          ListSection(
            header: const SettingsSectionTitle('Data'),
            hasLeading: true,
            children: [
              ListTile(
                enabled: analysisCount > 0,
                leading: const Icon(Icons.delete_outline),
                title: const Text('Delete the analyses'),
                subtitle: Text(
                  analysisCount == 1 ? '1 analyzed game' : '$analysisCount analyzed games',
                ),
                onTap: () => showConfirmDialog<void>(
                  context,
                  title: const Text('Delete all the analyses'),
                  isDestructiveAction: true,
                  onConfirm: () {
                    ref.read(localAnalysisServiceProvider.notifier).cancelAll();
                    ref.read(storedAnalysesProvider.notifier).deleteAll();
                  },
                ),
              ),
            ],
          ),
          ListSection(
            header: SettingsSectionTitle(context.l10n.about),
            hasLeading: true,
            footer: Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 10.0, 16.0, 0.0),
              child: Text(
                'ChessDotStock is free software (GPL-3.0), made from the code of Lichess Mobile and '
                'with Stockfish. It is not affiliated with Lichess or Chess.com.',
                style: TextStyle(fontSize: 13, color: ColorScheme.of(context).onSurfaceVariant),
              ),
            ),
            children: [
              ListTile(
                leading: const Icon(Icons.code),
                title: Text(context.l10n.sourceCode),
                subtitle: version == null ? null : Text('ChessDotStock $version'),
                onTap: () => launchUrl(
                  // The code of this very version, as the GPL asks: each release has a tag.
                  Uri.parse(version == null ? _kSourceUrl : '$_kSourceUrl/tree/v$version'),
                  mode: LaunchMode.externalApplication,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.fork_right),
                title: const Text('Original Lichess Mobile code'),
                onTap: () => launchUrl(
                  Uri.parse('https://github.com/lichess-org/mobile'),
                  mode: LaunchMode.externalApplication,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(context.l10n.privacyPolicy),
                onTap: () => launchUrl(
                  Uri.parse('$_kSourceUrl/blob/main/PRIVACY.md'),
                  mode: LaunchMode.externalApplication,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Licenses'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'ChessDotStock',
                  applicationVersion: version,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
