import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_preferences.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/service/server_analysis_service.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/chesscom/local_analysis_status.dart';
import 'package:lichess_mobile/src/widgets/acpl_chart.dart';
import 'package:lichess_mobile/src/widgets/game_summary_table.dart';
import 'package:material_ui/material_ui.dart';

class const ServerAnalysisSummary({
  required final ServerAnalysisSource? serverAnalysisSource,
  required final PlayersAnalysis? playersAnalysis,
  required final IMap<String, String> pgnHeaders,
  required final AcplChartParams? acplChartParams,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysisPrefs = ref.watch(analysisPreferencesProvider);

    final currentGameAnalysis = ref.watch(currentAnalysisProvider);

    final serverAnalysisAllowed = serverAnalysisSource != null;
    if (analysisPrefs.enableServerAnalysis == false || !serverAnalysisAllowed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              const Spacer(),
              Text(context.l10n.computerAnalysisDisabled),
              if (serverAnalysisAllowed)
                FilledButton.tonal(
                  onPressed: () {
                    ref.read(analysisPreferencesProvider.notifier).toggleServerAnalysis();
                  },
                  child: Text(context.l10n.enable),
                ),
              const Spacer(),
            ],
          ),
        ),
      );
    }

    final gameId = serverAnalysisSource!.gameId;
    final isRunning = serverAnalysisSource == currentGameAnalysis;

    return playersAnalysis != null
        ? ListView(
            children: [
              if (isRunning) LocalAnalysisStatus(gameId: gameId),
              if (acplChartParams != null) AcplChart(params: acplChartParams!),
              // The numbers mean nothing before all the positions of a local game are analyzed.
              if (!isRunning)
                GameSummaryTable(pgnHeaders: pgnHeaders, playersAnalysis: playersAnalysis!),
              if (!isRunning) LocalAnalysisStatus(gameId: gameId),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Center(child: LocalAnalysisStatus(gameId: gameId)),
              const Spacer(),
            ],
          );
  }
}
