import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_game.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_storage.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/share.dart';
import 'package:lichess_mobile/src/widgets/platform_context_menu_button.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// The actions to share the chess.com game [gameId], in a menu.
List<ContextMenuAction> makeChessComGameShareMenuActions(
  BuildContext context,
  WidgetRef ref, {
  required GameId gameId,
}) {
  Future<void> share(ShareParams Function(ChessComGame game) params) async {
    final storage = await ref.read(chessComStorageProvider.future);
    final game = await storage.getGame(gameId);
    if (game != null && context.mounted) await launchShareDialog(context, params(game));
  }

  return [
    ContextMenuAction(
      label: context.l10n.mobileShareGameURL,
      onPressed: () => share((game) => ShareParams(uri: Uri.parse(game.url))),
    ),
    ContextMenuAction(
      label: context.l10n.mobileShareGamePGN,
      onPressed: () => share((game) => ShareParams(text: game.pgn)),
    ),
    ContextMenuAction(
      label: context.l10n.appOpenOnChessCom,
      onPressed: () async {
        final storage = await ref.read(chessComStorageProvider.future);
        final game = await storage.getGame(gameId);
        if (game != null) {
          await launchUrl(Uri.parse(game.url), mode: LaunchMode.externalApplication);
        }
      },
    ),
  ];
}
