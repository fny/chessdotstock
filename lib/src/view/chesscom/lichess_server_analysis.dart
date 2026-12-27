import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_storage.dart';
import 'package:lichess_mobile/src/model/chesscom/lichess_analysis_repository.dart';
import 'package:lichess_mobile/src/model/chesscom/stored_analyses.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/local_analysis_service.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/platform_alert_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Replaces the analysis of the game [gameId] by the one of the Lichess server.
///
/// Lichess only analyses the games it has, for users who are signed in. The game is imported there
/// first, with the consent of the user since anyone can then see it, and the analysis is requested
/// by the user on the website.
Future<void> getLichessServerAnalysis(BuildContext context, WidgetRef ref, GameId gameId) async {
  final repository = ref.read(lichessAnalysisRepositoryProvider);
  final analyses = ref.read(storedAnalysesProvider.notifier);
  // Read first: the screen may be gone when they are needed.
  final games = ref.read(gameRepositoryProvider);
  final localAnalysis = ref.read(localAnalysisServiceProvider.notifier);
  final snackBar = SnackBarPresenter.of(context);
  final l10n = context.l10n;
  try {
    final storage = await ref.read(chessComStorageProvider.future);
    var lichessId = await storage.getLichessId(gameId);

    if (lichessId == null) {
      if (!context.mounted) return;
      final accepted = await _ask(
        context,
        title: l10n.appImportQuestion,
        content: l10n.appImportInfo,
        action: l10n.appImport,
      );
      if (!accepted) return;
      final game = await storage.getGame(gameId);
      if (game == null) return;
      lichessId = await repository.importGame(game.pgn);
      await storage.saveLichessId(gameId, lichessId);
    }

    final game = await games.getGame(gameId);
    final analysis = await repository.getAnalysis(lichessId, moveCount: game.steps.length - 1);
    if (analysis != null) {
      localAnalysis.cancel(gameId);
      await analyses.add(gameId, analysis, refresh: true);
      snackBar.show(l10n.appLichessAnalysisReceived, type: SnackBarType.success);
      return;
    }

    if (!context.mounted) return;
    final accepted = await _ask(
      context,
      title: l10n.appNotAnalyzedYet,
      content: l10n.appNotAnalyzedYetInfo(l10n.requestAComputerAnalysis),
      action: l10n.appOpenLichess,
    );
    if (accepted) {
      await launchUrl(lichessGameUri(lichessId), mode: LaunchMode.externalApplication);
    }
  } on ServerException catch (e) {
    snackBar.show(
      e.statusCode == 429
          ? l10n.appLichessTooManyRequests
          : l10n.appLichessRefused('${e.statusCode}'),
      type: SnackBarType.error,
    );
  } catch (_) {
    snackBar.show(l10n.appLichessUnreachable, type: SnackBarType.error);
  }
}

Future<bool> _ask(
  BuildContext context, {
  required String title,
  required String content,
  required String action,
}) async {
  final answer = await showAdaptiveDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (context) => PlatformAlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        PlatformDialogAction(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.l10n.cancel),
        ),
        PlatformDialogAction(onPressed: () => Navigator.of(context).pop(true), child: Text(action)),
      ],
    ),
  );
  return answer ?? false;
}
