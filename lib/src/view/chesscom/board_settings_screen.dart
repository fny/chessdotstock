import 'package:chessground/chessground.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/utils/screen.dart';
import 'package:lichess_mobile/src/view/settings/board_settings_screen.dart'
    show pieceShiftMethodl10n;
import 'package:lichess_mobile/src/widgets/adaptive_choice_picker.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:material_ui/material_ui.dart';

/// The board settings of Lichess Mobile that matter to an analysis board.
///
/// The ones about playing (clocks, premoves, move confirmation, zen mode...) are left out, and the
/// look of the board is in the theme settings.
class const AnalysisBoardSettingsScreen({super.key}) extends ConsumerWidget {
  static Route<dynamic> buildRoute() =>
      buildScreenRoute(screen: const AnalysisBoardSettingsScreen());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(boardPreferencesProvider);
    final notifier = ref.read(boardPreferencesProvider.notifier);
    final pieceNotation =
        (ref.watch(accountPreferencesProvider).value ?? defaultAccountPreferences).pieceNotation;

    return PlatformScaffold(
      appBar: PlatformAppBar(title: Text(context.l10n.mobileBoardSettings)),
      body: ListView(
        children: [
          ListSection(
            header: SettingsSectionTitle(context.l10n.preferencesDisplay),
            children: [
              SettingsListTile(
                settingsLabel: Text(context.l10n.preferencesPgnPieceNotation),
                settingsValue: pieceNotation.label(context.l10n),
                onTap: () => showChoicePicker(
                  context,
                  choices: PieceNotation.values,
                  selectedItem: pieceNotation,
                  labelBuilder: (notation) => Text(notation.label(context.l10n)),
                  onSelectedItemChanged: (PieceNotation? notation) => ref
                      .read(accountPreferencesProvider.notifier)
                      .setPieceNotation(notation ?? pieceNotation),
                ),
              ),
              SwitchSettingTile(
                title: Text(context.l10n.preferencesBoardHighlights),
                value: prefs.boardHighlights,
                onChanged: (_) => notifier.toggleBoardHighlights(),
              ),
              SwitchSettingTile(
                title: Text(context.l10n.preferencesPieceDestinations),
                value: prefs.showLegalMoves,
                onChanged: (_) => notifier.toggleShowLegalMoves(),
              ),
              SwitchSettingTile(
                title: Text(context.l10n.preferencesPieceAnimation),
                value: prefs.pieceAnimation,
                onChanged: (_) => notifier.togglePieceAnimation(),
              ),
              if (isTabletOrLarger(context))
                SettingsListTile(
                  settingsLabel: Text(context.l10n.mobileBoardPositionLandscape),
                  settingsValue: prefs.landscapeBoardPosition.label(context.l10n),
                  onTap: () => showChoicePicker(
                    context,
                    choices: LandscapeBoardPosition.values,
                    selectedItem: prefs.landscapeBoardPosition,
                    labelBuilder: (position) => Text(position.label(context.l10n)),
                    onSelectedItemChanged: (LandscapeBoardPosition? position) =>
                        notifier.setLandscapeBoardPosition(position ?? .left),
                  ),
                ),
            ],
          ),
          ListSection(
            header: const SettingsSectionTitle('Moving pieces'),
            children: [
              SettingsListTile(
                settingsLabel: Text(context.l10n.preferencesHowDoYouMovePieces),
                settingsValue: pieceShiftMethodl10n(context, prefs.pieceShiftMethod),
                onTap: () => showChoicePicker(
                  context,
                  choices: PieceShiftMethod.values,
                  selectedItem: prefs.pieceShiftMethod,
                  labelBuilder: (method) => Text(pieceShiftMethodl10n(context, method)),
                  onSelectedItemChanged: (PieceShiftMethod? method) =>
                      notifier.setPieceShiftMethod(method ?? .either),
                ),
              ),
              SwitchSettingTile(
                title: Text(context.l10n.mobilePrefMagnifyDraggedPiece),
                value: prefs.magnifyDraggedPiece,
                onChanged: (_) => notifier.toggleMagnifyDraggedPiece(),
              ),
              SwitchSettingTile(
                title: Text(context.l10n.mobileSettingsTouchFeedback),
                subtitle: Text(context.l10n.mobileSettingsTouchFeedbackSubtitle, maxLines: 5),
                value: prefs.hapticFeedback,
                onChanged: (_) => notifier.toggleHapticFeedback(),
              ),
              SwitchSettingTile(
                title: Text(context.l10n.mobileSettingsShapeDrawing),
                subtitle: Text(context.l10n.mobileSettingsShapeDrawingSubtitle, maxLines: 5),
                value: prefs.enableShapeDrawings,
                onChanged: (_) => notifier.toggleEnableShapeDrawings(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
