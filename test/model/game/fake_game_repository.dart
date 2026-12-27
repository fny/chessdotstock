import 'dart:convert';

import 'package:flutter_riverpod/misc.dart' show Override, ProviderOrFamily;
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';

/// Serves games from their Lichess JSON. Loading any other game fails.
class const FakeGameRepository(final Map<GameId, String> _games) implements GameRepository {
  @override
  Future<ExportedGame> getGame(GameId id) async => switch (_games[id]) {
    final json? => ExportedGame.fromServerJson(jsonDecode(json) as Map<String, dynamic>),
    null => throw StateError('Game $id is not on this device.'),
  };
}

/// Overrides the game repository with one that serves [games].
Map<ProviderOrFamily, Override> gameRepositoryOverride(Map<GameId, String> games) => {
  gameRepositoryProvider: gameRepositoryProvider.overrideWithValue(FakeGameRepository(games)),
};
