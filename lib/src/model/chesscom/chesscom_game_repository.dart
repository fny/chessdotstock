import 'package:lichess_mobile/src/model/chesscom/chesscom_game_converter.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_storage.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';

/// A [GameRepository] that also has the chess.com games stored on this device.
///
/// It is what lets every screen made for Lichess games work with them.
class const ChessComGameRepository(
  super.client,
  super.aggregator,
  super.storage,
  final Future<ChessComStorage> Function() _openStorage,
) extends GameRepository {
  @override
  Future<ExportedGame> getGame(GameId id, {bool withBookmarked = false}) async {
    if (!id.isLocal) return await super.getGame(id, withBookmarked: withBookmarked);

    final storage = await _openStorage();
    final game = await storage.getGame(id);
    if (game == null) throw Exception('Game $id is not on this device.');
    final json = chessComGameToLichessJson(game);
    final analysis = await storage.getAnalysis(id);
    return ExportedGame.fromServerJson(analysis?.addTo(json) ?? json);
  }
}
