import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_game.dart';
import 'package:lichess_mobile/src/model/chesscom/stored_analyses.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/service/local_analysis_service.dart';
import 'package:lichess_mobile/src/styles/icon_extensions.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// A game of [username], in a list. Opens the analysis board.
class const ChessComGameTile({
  required final ChessComGame game,
  required final String username,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = game.id;
    final side = game.sideOf(username);
    final opponent = game.playerOf(side.opposite);
    final variant = game.variant;

    final analysis = ref.watch(storedAnalysesProvider.select((analyses) => analyses.value?[id]));
    final (isRunning, isWaiting) = ref.watch(
      localAnalysisServiceProvider.select(
        (state) => (state.running?.gameId == id, state.queue.contains(id)),
      ),
    );
    final accuracy = side == Side.white ? analysis?.whiteAccuracy : analysis?.blackAccuracy;

    final (result, resultLabel, color) = switch (game.winner) {
      null => ('½', context.l10n.draw, textShade(context, Styles.subtitleOpacity)),
      final winner when winner == side => ('▲', context.l10n.victory, context.lichessColors.green),
      _ => ('▼', context.l10n.defeat, context.lichessColors.red),
    };

    return ListTile(
      enabled: variant != null,
      onTap: () => Navigator.of(context).push(
        AnalysisScreen.buildRoute(
          // From the start of the game rather than its end.
          AnalysisOptions.archivedGame(orientation: side, gameId: id, initialMoveCursor: 0),
        ),
      ),
      onLongPress: () => showAdaptiveActionSheet<void>(
        context: context,
        actions: [
          if (!isRunning && !isWaiting && analysis == null)
            BottomSheetAction(
              makeLabel: (context) => Text(context.l10n.appAnalyzeGame),
              onPressed: () => ref.read(localAnalysisServiceProvider.notifier).enqueue([id]),
            ),
          if (isRunning || isWaiting)
            BottomSheetAction(
              makeLabel: (context) => Text(context.l10n.appCancelAnalysis),
              onPressed: () => ref.read(localAnalysisServiceProvider.notifier).cancel(id),
            ),
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.appOpenOnChessCom),
            onPressed: () => launchUrl(Uri.parse(game.url), mode: LaunchMode.externalApplication),
          ),
        ],
      ),
      leading: Icon(
        variant != null
            ? Perf.fromVariantAndSpeed(variant, game.timeClass.speed).icon
            : Icons.block,
        color: variant != null ? perfIconColor(context) : null,
      ),
      title: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: opponent.username),
            if (opponent.rating case final rating?)
              TextSpan(
                text: '  $rating',
                style: TextStyle(color: textShade(context, Styles.subtitleOpacity)),
              ),
          ],
        ),
        maxLines: 1,
        overflow: .ellipsis,
      ),
      subtitle: Text(
        [
          game.clockLabel(context.l10n),
          relativeDate(context.l10n, game.endTime, shortDate: false),
          if (variant == null) context.l10n.appNotSupported else ?game.openingName,
        ].join(' • '),
        maxLines: 1,
        overflow: .ellipsis,
      ),
      trailing: Row(
        mainAxisSize: .min,
        spacing: 10.0,
        children: [
          if (isRunning)
            const SizedBox.square(dimension: 16, child: CircularProgressIndicator.adaptive())
          else if (isWaiting)
            Icon(
              Icons.schedule,
              size: 18,
              color: textShade(context, 0.4),
              semanticLabel: context.l10n.waiting,
            )
          else if (accuracy != null)
            Text('$accuracy%', semanticsLabel: '${context.l10n.accuracy}: $accuracy%'),
          Text(
            result,
            semanticsLabel: resultLabel,
            style: TextStyle(color: color, fontSize: 16, fontWeight: .bold),
          ),
        ],
      ),
    );
  }
}
