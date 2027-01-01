import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/chesscom/stored_analyses.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/service/local_analysis_service.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:material_ui/material_ui.dart';

/// The button of a bottom bar for the analysis of a game on this device.
///
/// On iOS it has the word "Analyze" next to its icon. A ring around the icon shows how far the
/// analysis is while it runs, or waits for its turn. A check mark says that the game has an
/// analysis.
class const AnalyzeGameButton({
  required final GameId gameId,
  required final VoidCallback onTap,
  required final VoidCallback onLongPress,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The part of the analysis that is done; `null` when the game is not being analyzed.
    final fraction = ref.watch(
      localAnalysisServiceProvider.select(
        (state) => state.running?.gameId == gameId
            ? state.running!.fraction
            : state.queue.contains(gameId)
            ? 0.0
            : null,
      ),
    );
    final isAnalyzed = ref.watch(
      storedAnalysesProvider.select((analyses) => analyses.value?[gameId] != null),
    );
    final primary = ColorScheme.of(context).primary;

    final ring = fraction == null
        ? null
        : CircularProgressIndicator(
            value: fraction,
            strokeWidth: 3,
            strokeCap: .round,
            backgroundColor: primary.withValues(alpha: 0.2),
          );
    final check = Transform.translate(
      offset: const Offset(11, -11),
      child: Icon(CupertinoIcons.checkmark_circle_fill, size: 16, color: primary),
    );

    if (BottomBar.isGlass(context)) {
      return BottomBarGlassButton(
        semanticsLabel: context.l10n.appAnalyzeGame,
        onTap: onTap,
        onLongPress: onLongPress,
        child: Row(
          mainAxisSize: .min,
          spacing: 8.0,
          children: [
            Stack(
              alignment: .center,
              children: [
                if (ring != null) ...[
                  // The ring goes over the edges of the place of the icon, for the button to keep
                  // its width.
                  SizedBox.square(
                    dimension: 24,
                    child: OverflowBox(
                      maxWidth: 32,
                      maxHeight: 32,
                      child: SizedBox.square(dimension: 32, child: ring),
                    ),
                  ),
                  const Icon(CupertinoIcons.chart_bar_alt_fill, size: 16),
                ] else ...[
                  const Icon(CupertinoIcons.chart_bar_alt_fill),
                  if (isAnalyzed) check,
                ],
              ],
            ),
            Flexible(child: Text(context.l10n.appAnalyze, maxLines: 1, overflow: .ellipsis)),
          ],
        ),
      );
    }

    return GestureDetector(
      onLongPress: onLongPress,
      child: Stack(
        alignment: .center,
        children: [
          BottomBarButton(
            icon: CupertinoIcons.chart_bar_alt_fill,
            label: context.l10n.appAnalyzeGame,
            showTooltip: false,
            onTap: onTap,
          ),
          if (ring != null)
            IgnorePointer(child: SizedBox.square(dimension: 40, child: ring))
          else if (isAnalyzed)
            IgnorePointer(child: check),
        ],
      ),
    );
  }
}
