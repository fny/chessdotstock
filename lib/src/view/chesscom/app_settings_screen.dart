import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_preferences.dart';
import 'package:lichess_mobile/src/model/chesscom/precompute_preferences.dart';
import 'package:lichess_mobile/src/model/chesscom/stored_analyses.dart';
import 'package:lichess_mobile/src/model/common/preloaded_data.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/service/local_analysis_service.dart';
import 'package:lichess_mobile/src/styles/night_shift.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/chesscom/board_settings_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/language_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/precompute_settings_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/switch_player_sheet.dart';
import 'package:lichess_mobile/src/view/chesscom/welcome_screen.dart';
import 'package:lichess_mobile/src/view/settings/engine_settings_screen.dart';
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

    // For what this screen opens (sheets, dialogs) to have the same theme.
    return Theme(
      data: NightShift.themeOf(context),
      child: Builder(
        builder: (context) => PlatformScaffold(
          appBar: PlatformAppBar(title: Text(context.l10n.settingsSettings)),
          body: ListView(
            children: [
              if (username != null)
                ListSection(
                  hasLeading: true,
                  children: [
                    SettingsListTile(
                      icon: const Icon(CupertinoIcons.person_crop_circle),
                      settingsLabel: Text(context.l10n.appSwitchPlayer),
                      settingsValue: username,
                      onTap: () => showSwitchPlayerSheet(context, ref),
                      onLongPress: () => showAdaptiveActionSheet<void>(
                        context: context,
                        actions: [
                          BottomSheetAction(
                            makeLabel: (context) => Text(context.l10n.appHomeScreen),
                            onPressed: () =>
                                Navigator.of(context).push(WelcomeScreen.buildPreviewRoute()),
                          ),
                          BottomSheetAction(
                            makeLabel: (context) => Text(context.l10n.appClearAll),
                            isDestructiveAction: true,
                            onPressed: () =>
                                ref.read(chessComPreferencesProvider.notifier).forgetOthers(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ListSection(
                header: SettingsSectionTitle(context.l10n.appAnalysis),
                hasLeading: true,
                children: [
                  SettingsListTile(
                    icon: const Icon(CupertinoIcons.speedometer),
                    settingsLabel: Text(context.l10n.appGameAnalysis),
                    settingsValue: strength.label(context.l10n),
                    onTap: () => Navigator.of(context).push(PrecomputeSettingsScreen.buildRoute()),
                  ),
                  SettingsListTile(
                    icon: const Icon(CupertinoIcons.gear_alt),
                    settingsLabel: Text(context.l10n.appLiveEngine),
                    settingsValue: engine.shortLabel,
                    onTap: () => Navigator.of(context).push(EngineSettingsScreen.buildRoute()),
                  ),
                ],
              ),
              ListSection(
                header: SettingsSectionTitle(context.l10n.appAppearance),
                hasLeading: true,
                children: [
                  ListTile(
                    leading: const Icon(CupertinoIcons.square_grid_2x2),
                    title: Text(context.l10n.mobileBoardSettings),
                    onTap: () =>
                        Navigator.of(context).push(AnalysisBoardSettingsScreen.buildRoute()),
                  ),
                  ListTile(
                    leading: const Icon(CupertinoIcons.paintbrush),
                    title: Text(context.l10n.appBoardTheme),
                    onTap: () => Navigator.of(context).push(ThemeSettingsScreen.buildRoute()),
                  ),
                  SettingsListTile(
                    icon: const Icon(CupertinoIcons.globe),
                    settingsLabel: Text(context.l10n.language),
                    settingsValue: localeName(Localizations.localeOf(context)),
                    onTap: () => Navigator.of(context).push(LanguageScreen.buildRoute()),
                  ),
                ],
              ),
              ListSection(
                header: SettingsSectionTitle(context.l10n.appData),
                hasLeading: true,
                children: [
                  ListTile(
                    enabled: analysisCount > 0,
                    leading: const Icon(CupertinoIcons.trash),
                    title: Text(context.l10n.appDeleteAnalyses),
                    subtitle: Text(context.l10n.appAnalyzedGames('$analysisCount')),
                    onTap: () => showConfirmDialog<void>(
                      context,
                      title: Text(context.l10n.appDeleteAllAnalyses),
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
                    context.l10n.appAboutInfo,
                    style: TextStyle(fontSize: 13, color: ColorScheme.of(context).onSurfaceVariant),
                  ),
                ),
                children: [
                  ListTile(
                    leading: const Icon(CupertinoIcons.chevron_left_slash_chevron_right),
                    title: Text(context.l10n.sourceCode),
                    subtitle: version == null ? null : Text('chess[dot]stock $version'),
                    onTap: () => launchUrl(
                      // The code of this very version, as the GPL asks: each release has a tag.
                      Uri.parse(version == null ? _kSourceUrl : '$_kSourceUrl/tree/v$version'),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                  ListTile(
                    leading: const Icon(CupertinoIcons.arrow_branch),
                    title: Text(context.l10n.appOriginalCode),
                    onTap: () => launchUrl(
                      Uri.parse('https://github.com/lichess-org/mobile'),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                  ListTile(
                    leading: const Icon(CupertinoIcons.hand_raised),
                    title: Text(context.l10n.privacyPolicy),
                    onTap: () => launchUrl(
                      Uri.parse('$_kSourceUrl/blob/main/PRIVACY.md'),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                  ListTile(
                    leading: const Icon(CupertinoIcons.doc_text),
                    title: Text(context.l10n.appLicenses),
                    onTap: () => showLicensePage(
                      context: context,
                      applicationName: 'chess[dot]stock',
                      applicationVersion: version,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
