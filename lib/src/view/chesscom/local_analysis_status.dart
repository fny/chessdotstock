import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/chesscom/precompute_preferences.dart';
import 'package:lichess_mobile/src/model/chesscom/stored_analyses.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/game_repository_providers.dart';
import 'package:lichess_mobile/src/service/local_analysis_service.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/chesscom/lichess_server_analysis.dart';
import 'package:lichess_mobile/src/view/chesscom/precompute_settings_screen.dart';
import 'package:material_ui/material_ui.dart';

/// The state of the analysis of the game [gameId], which is not on lichess.org, and what can be
/// done about it.
class const LocalAnalysisStatus({required final GameId gameId, super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.watch(localAnalysisServiceProvider.notifier);
    final (progress, isWaiting) = ref.watch(
      localAnalysisServiceProvider.select(
        (state) =>
            (state.running?.gameId == gameId ? state.running : null, state.queue.contains(gameId)),
      ),
    );
    final analysis = ref.watch(
      storedAnalysesProvider.select((analyses) => analyses.value?[gameId]),
    );
    final prefs = ref.watch(precomputePreferencesProvider);
    final limitLabel = prefs.limitLabel(context.l10n);
    final captionStyle = TextStyle(fontSize: 13, color: textShade(context, Styles.subtitleOpacity));

    // Low enough for each link to be close to what it is about.
    const linkStyle = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(64, 36)),
      tapTargetSize: .shrinkWrap,
    );

    if (progress != null) {
      return Padding(
        padding: Styles.bodyPadding,
        child: Column(
          mainAxisSize: .min,
          spacing: 10.0,
          children: [
            Row(
              spacing: 10.0,
              children: [
                Image.asset('assets/images/stockfish/icon.webp', width: 28, height: 28),
                Expanded(
                  child: Text(
                    progress.isWaitingForEngine
                        ? context.l10n.appPausedForBoard
                        : context.l10n.appAnalyzingPosition(
                            '${progress.done}',
                            '${progress.total}',
                          ),
                  ),
                ),
                TextButton(
                  onPressed: () => service.cancel(gameId),
                  child: Text(context.l10n.cancel),
                ),
              ],
            ),
            LinearProgressIndicator(value: progress.fraction),
            Text(
              [
                limitLabel,
                if (progress.fromCloud > 0)
                  '${context.l10n.appLichessCloud}: ${progress.fromCloud}',
              ].join(' • '),
              style: captionStyle,
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: Styles.bodyPadding,
      child: Column(
        mainAxisSize: .min,
        children: [
          if (isWaiting) ...[
            Text(context.l10n.appWaitingForTurn),
            const SizedBox(height: 12.0),
            FilledButton.tonal(
              onPressed: () => service.analyseNow(gameId),
              child: Text(context.l10n.appAnalyzeNow),
            ),
            const SizedBox(height: 8.0),
          ] else if (analysis != null) ...[
            Text(
              context.l10n.appAnalysisBy(analysisEngineLabel(context.l10n, analysis.engine)),
              style: captionStyle,
              textAlign: .center,
            ),
            TextButton(
              style: linkStyle,
              onPressed: () async {
                // The moves are shown without the old analysis before the new one comes in.
                await ref.read(storedAnalysesProvider.notifier).remove(gameId);
                await ref.read(archivedGameProvider(gameId).future);
                service.analyseNow(gameId);
              },
              child: Text(context.l10n.appAnalyzeAgain(prefs.strength.label(context.l10n))),
            ),
          ] else ...[
            FilledButton.tonal(
              onPressed: () => service.analyseNow(gameId),
              child: Text(context.l10n.appAnalyzeGame),
            ),
            const SizedBox(height: 12.0),
            Text(prefs.levelLabel(context.l10n), style: captionStyle),
          ],
          if (analysis == null)
            TextButton(
              style: linkStyle,
              onPressed: () => Navigator.of(context).push(PrecomputeSettingsScreen.buildRoute()),
              child: Text(context.l10n.appChangeStrength),
            ),
          const SizedBox(height: 12.0),
          TextButton(
            style: linkStyle,
            onPressed: () => getLichessServerAnalysis(context, ref, gameId),
            child: Text(context.l10n.appGetLichessAnalysis),
          ),
        ],
      ),
    );
  }
}

/// Shows the progress of the games that are being analyzed, at the bottom of a screen.
class const LocalAnalysisQueueBar({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(localAnalysisServiceProvider);
    if (!state.isActive) return const SizedBox.shrink();

    final progress = state.running;
    return Material(
      color: ColorScheme.of(context).surfaceContainerHigh,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: .min,
          children: [
            LinearProgressIndicator(value: progress?.fraction ?? 0, minHeight: 3),
            Padding(
              padding: const EdgeInsets.only(left: 16.0, right: 8.0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      progress?.isWaitingForEngine ?? false
                          ? context.l10n.appPausedForBoard
                          : [
                              context.l10n.appAnalyzingGame('${state.current}', '${state.total}'),
                              if (progress != null && progress.total > 0)
                                '${(progress.fraction * 100).round()}%',
                            ].join(' • '),
                    ),
                  ),
                  TextButton(
                    onPressed: () => ref.read(localAnalysisServiceProvider.notifier).cancelAll(),
                    child: Text(context.l10n.stop),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
