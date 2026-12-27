import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_game_converter.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_storage.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';

/// A provider for the [GameRepository].
final gameRepositoryProvider = Provider<GameRepository>(
  (ref) => GameRepository(() => ref.read(chessComStorageProvider.future)),
  name: 'GameRepositoryProvider',
);

/// The chess.com games stored on this device, as Lichess games.
///
/// It is what lets the screens made for Lichess games work with them.
class const GameRepository(final Future<ChessComStorage> Function() _openStorage) {
  Future<ExportedGame> getGame(GameId id) async {
    final storage = await _openStorage();
    final game = await storage.getGame(id);
    // An error rather than an exception, for the providers not to try again: it would fail the same.
    if (game == null) throw StateError('Game $id is not on this device.');
    final json = chessComGameToLichessJson(game);
    final analysis = await storage.getAnalysis(id);
    return ExportedGame.fromServerJson(analysis?.addTo(json) ?? json);
  }
}
