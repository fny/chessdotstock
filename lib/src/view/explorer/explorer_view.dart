import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/explorer/tablebase.dart';
import 'package:lichess_mobile/src/service/opening_service.dart';
import 'package:lichess_mobile/src/styles/night_shift.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/explorer/opening_explorer_view.dart';
import 'package:lichess_mobile/src/view/explorer/tablebase_view.dart';
import 'package:material_ui/material_ui.dart';

/// Unified explorer view that shows either opening explorer or tablebase
/// based on the position state (opening vs endgame)

const kExplorerTableRowVerticalPadding = 10.0;
const kExplorerTableRowHorizontalPadding = 8.0;
const kExplorerTableRowPadding = EdgeInsets.symmetric(
  horizontal: kExplorerTableRowHorizontalPadding,
  vertical: kExplorerTableRowVerticalPadding,
);
const kHeaderTextStyle = TextStyle(fontSize: 12);

/// The colors of the shares of White, of the draws and of Black, the same as on the score bar and
/// on the charts of a game.
Color whiteBoxColor(BuildContext context) => NightShift.whiteSide;

Color blackBoxColor(BuildContext context) => NightShift.blackSide;

/// Half way between the colors of the two players. The text on it is dark, as on White's share.
Color drawBoxColor(BuildContext context) => const Color(0xFF93B964);

/// The color of the row at [index] of a table of the explorer: every second row is a card.
Color explorerRowColor(BuildContext context, int index) {
  final colors = NightShift.of(context);
  return index.isEven ? colors.background : colors.card;
}

/// The color of a header of a table of the explorer.
Color explorerHeaderColor(BuildContext context) => NightShift.of(context).line;

/// Resolves the [Opening] to display in the opening explorer, or `null` when
/// the variant has no opening book.
///
/// Falls back to the deepest ancestor opening ([branchOpening]) when the current
/// node has no opening of its own.
Opening? explorerOpening(
  BuildContext context, {
  required Variant variant,
  required bool isRootNode,
  required Opening? nodeOpening,
  required Opening? branchOpening,
}) {
  if (!kOpeningAllowedVariants.contains(variant)) return null;
  if (isRootNode) {
    return LightOpening(eco: '', name: context.l10n.startPosition);
  }
  return nodeOpening ?? branchOpening;
}

class const ExplorerView({
  required final Side pov,
  required final Position position,
  required final void Function(Move) onMoveSelected,
  required final bool isComputerAnalysisAllowed,
  final Opening? opening,
}) extends ConsumerWidget {
  bool get tablebaseRelevant => isTablebaseRelevant(position);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (position.isCheckmate) {
      return Center(child: Text(context.l10n.checkmate));
    }
    if (position.isStalemate) {
      return Center(child: Text(context.l10n.stalemate));
    }
    if (position.isInsufficientMaterial) {
      return Center(child: Text(context.l10n.insufficientMaterial));
    }

    if (tablebaseRelevant && isComputerAnalysisAllowed) {
      return TablebaseView(position: position, onMoveSelected: onMoveSelected);
    }

    return OpeningExplorerView(
      pov: pov,
      shouldDisplayGames: isComputerAnalysisAllowed,
      position: position,
      opening: opening,
      onMoveSelected: onMoveSelected,
    );
  }
}
