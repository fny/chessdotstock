import 'package:chessground/chessground.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:material_ui/material_ui.dart';

part 'board_preferences.freezed.dart';
part 'board_preferences.g.dart';

const kBoardDefaultBrightnessFilter = 1.0;
const kBoardDefaultContrastFilter = 1.0;
const kBoardDefaultHueFilter = 0.0;

/// The brightness filter of the boards when they are dimmed in dark mode.
const kBoardDimmedBrightnessFilter = 0.85;

final boardPreferencesProvider = NotifierProvider<BoardPreferences, BoardPrefs>(
  BoardPreferences.new,
  name: 'BoardPreferencesProvider',
);

class BoardPreferences() extends Notifier<BoardPrefs> with PreferencesStorage<BoardPrefs> {
  @override
  @protected
  PrefCategory get prefCategory => PrefCategory.board;

  @override
  @protected
  BoardPrefs get defaults => BoardPrefs.defaults;

  @override
  BoardPrefs fromJson(Map<String, dynamic> json) => BoardPrefs.fromJson(json);

  @override
  BoardPrefs build() {
    return fetch();
  }

  Future<void> setPieceSet(PieceSet pieceSet) {
    return save(state.copyWith(pieceSet: pieceSet));
  }

  Future<void> setBoardTheme(BoardTheme boardTheme) async {
    await save(state.copyWith(boardTheme: boardTheme));
  }

  Future<void> setPieceShiftMethod(PieceShiftMethod pieceShiftMethod) async {
    await save(state.copyWith(pieceShiftMethod: pieceShiftMethod));
  }

  Future<void> toggleHapticFeedback() {
    return save(state.copyWith(hapticFeedback: !state.hapticFeedback));
  }

  Future<void> toggleShowLegalMoves() {
    return save(state.copyWith(showLegalMoves: !state.showLegalMoves));
  }

  Future<void> toggleBoardHighlights() {
    return save(state.copyWith(boardHighlights: !state.boardHighlights));
  }

  Future<void> toggleCoordinates() {
    return save(state.copyWith(coordinates: !state.coordinates));
  }

  Future<void> toggleBorder() {
    return save(state.copyWith(showBorder: !state.showBorder));
  }

  Future<void> toggleDimInDarkMode() {
    return save(state.copyWith(dimInDarkMode: !state.dimInDarkMode));
  }

  Future<void> togglePieceAnimation() {
    return save(state.copyWith(pieceAnimation: !state.pieceAnimation));
  }

  Future<void> toggleMagnifyDraggedPiece() {
    return save(state.copyWith(magnifyDraggedPiece: !state.magnifyDraggedPiece));
  }

  Future<void> setLandscapeBoardPosition(LandscapeBoardPosition landscapeBoardPosition) {
    return save(state.copyWith(landscapeBoardPosition: landscapeBoardPosition));
  }

  Future<void> toggleEnableShapeDrawings() {
    return save(state.copyWith(enableShapeDrawings: !state.enableShapeDrawings));
  }

  Future<void> setShapeColor(ShapeColor shapeColor) {
    return save(state.copyWith(shapeColor: shapeColor));
  }

  Future<void> adjustColors({double? brightness, double? contrast, double? hue}) {
    return save(
      state.copyWith(
        brightness: brightness ?? state.brightness,
        contrast: contrast ?? state.contrast,
        hue: hue ?? state.hue,
      ),
    );
  }
}

@Freezed(fromJson: true, toJson: true)
sealed class const BoardPrefs._() with _$BoardPrefs implements Serializable {
  @Assert(
    'brightness >= 0.2 && brightness <= 1.4, contrast >= 0.4 && contrast <= 2.0 && hue >= 0.0 && hue <= 360.0',
  )
  const factory({
    @JsonKey(defaultValue: PieceSet.cburnett, unknownEnumValue: PieceSet.cburnett)
    required PieceSet pieceSet,
    @JsonKey(defaultValue: BoardTheme.brown, unknownEnumValue: BoardTheme.brown)
    required BoardTheme boardTheme,
    required bool hapticFeedback,
    required bool showLegalMoves,
    required bool boardHighlights,
    required bool coordinates,
    required bool pieceAnimation,
    @JsonKey(
      defaultValue: LandscapeBoardPosition.left,
      unknownEnumValue: LandscapeBoardPosition.left,
    )
    required LandscapeBoardPosition landscapeBoardPosition,
    @JsonKey(defaultValue: PieceShiftMethod.either, unknownEnumValue: PieceShiftMethod.either)
    required PieceShiftMethod pieceShiftMethod,

    /// Whether to enable shape drawings on the board for games and puzzles.
    @JsonKey(defaultValue: true) required bool enableShapeDrawings,
    @JsonKey(defaultValue: true) required bool magnifyDraggedPiece,
    @JsonKey(defaultValue: ShapeColor.green, unknownEnumValue: ShapeColor.green)
    required ShapeColor shapeColor,
    @JsonKey(defaultValue: false) required bool showBorder,

    /// Whether to dim the boards in dark mode, overriding the [brightness] filter.
    ///
    /// On for new installs ([defaults]), off for stored preferences that predate the setting.
    @JsonKey(defaultValue: false) required bool dimInDarkMode,
    @JsonKey(defaultValue: kBoardDefaultBrightnessFilter) required double brightness,
    @JsonKey(defaultValue: kBoardDefaultContrastFilter) required double contrast,
    @JsonKey(defaultValue: kBoardDefaultHueFilter) required double hue,
  }) = _BoardPrefs;

  static const defaults = BoardPrefs(
    pieceSet: PieceSet.cburnett,
    boardTheme: BoardTheme.brown,
    hapticFeedback: true,
    showLegalMoves: true,
    boardHighlights: true,
    coordinates: true,
    pieceAnimation: true,
    landscapeBoardPosition: LandscapeBoardPosition.left,
    pieceShiftMethod: PieceShiftMethod.either,
    enableShapeDrawings: true,
    magnifyDraggedPiece: true,
    shapeColor: ShapeColor.green,
    showBorder: false,
    dimInDarkMode: true,
    brightness: kBoardDefaultBrightnessFilter,
    contrast: kBoardDefaultContrastFilter,
    hue: kBoardDefaultHueFilter,
  );

  /// Whether the boards are dimmed when the app has the [appBrightness], overriding the
  /// [brightness] filter.
  bool isDimmed(Brightness appBrightness) => dimInDarkMode && appBrightness == .dark;

  /// The brightness filter to apply to the boards when the app has the [appBrightness].
  double effectiveBrightness(Brightness appBrightness) =>
      isDimmed(appBrightness) ? kBoardDimmedBrightnessFilter : brightness;

  ChessboardSettings toBoardSettings(Variant variant, {required Brightness appBrightness}) {
    return ChessboardSettings(
      pieceAssets: pieceSet.assets,
      colorScheme: boardTheme.colors,
      brightness: effectiveBrightness(appBrightness),
      contrast: contrast,
      hue: hue,
      border: showBorder
          ? BoardBorder(color: darken(boardTheme.colors.darkSquare, 0.2), width: 16.0)
          : null,
      showValidMoves: showLegalMoves,
      showLastMove: boardHighlights,
      enableCoordinates: coordinates,
      animationDuration: pieceAnimationDuration,
      dragFeedbackScale: magnifyDraggedPiece ? 2.0 : 1.0,
      dragFeedbackOffset: Offset(0.0, magnifyDraggedPiece ? -1.0 : 0.0),
      pieceShiftMethod: pieceShiftMethod,
      drawShape: DrawShapeOptions(enable: enableShapeDrawings, newShapeColor: shapeColor.color),
      enableDrops: variant == Variant.crazyhouse,
      canPromoteToKing: variant == Variant.antichess,
    );
  }

  factory fromJson(Map<String, dynamic> json) {
    return _$BoardPrefsFromJson(json);
  }

  Duration get pieceAnimationDuration =>
      pieceAnimation ? const Duration(milliseconds: 150) : Duration.zero;
}

/// Colors taken from lila: https://github.com/lichess-org/chessground/blob/54a7e71bf88701c1109d3b9b8106b464012b94cf/src/state.ts#L178
enum ShapeColor() {
  green,
  red,
  blue,
  yellow;

  Color get color => Color(switch (this) {
    ShapeColor.green => 0x15781B,
    ShapeColor.red => 0x882020,
    ShapeColor.blue => 0x003088,
    ShapeColor.yellow => 0xe68f00,
  }).withAlpha(0xAA);
}

/// The chessboard theme.
enum BoardTheme(final String label, final String gifApiName) {
  brown('Brown', 'brown'),
  blue('Blue', 'blue'),
  green('Green', 'green'),
  purple('Purple', 'purple'),
  ic('IC', 'ic');

  ChessboardColorScheme get colors => switch (this) {
    .brown => ChessboardColorScheme.brown,
    .blue => ChessboardColorScheme.blue,
    .green => ChessboardColorScheme.green,
    .purple => ChessboardColorScheme.purple,
    .ic => ChessboardColorScheme.ic,
  };

  Widget get thumbnail => switch (this) {
    BoardTheme.ic => SizedBox(
      height: 44,
      width: 44 * 6,
      child: Row(
        children: [
          for (final c in const [1, 2, 3, 4, 5, 6])
            Container(
              width: 44,
              color: c.isEven ? BoardTheme.ic.colors.darkSquare : BoardTheme.ic.colors.lightSquare,
            ),
        ],
      ),
    ),
    _ => Image.asset(
      'assets/board-thumbnails/$name.jpg',
      height: 44,
      errorBuilder: (context, o, st) => const SizedBox.shrink(),
    ),
  };
}

enum LandscapeBoardPosition(final TextDirection textDirection) {
  left(TextDirection.ltr),
  right(TextDirection.rtl);

  String label(AppLocalizations l10n) => switch (this) {
    LandscapeBoardPosition.left => l10n.mobilePositionLeft,
    LandscapeBoardPosition.right => l10n.mobilePositionRight,
  };
}
