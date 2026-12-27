import 'dart:convert';

import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' show Client;
import 'package:lichess_mobile/src/model/chesscom/chesscom_storage.dart';
import 'package:lichess_mobile/src/model/chesscom/lila_analysis.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/network/http.dart';

/// A provider for [LichessAnalysisRepository].
final lichessAnalysisRepositoryProvider = Provider<LichessAnalysisRepository>(
  (Ref ref) => LichessAnalysisRepository(ref.watch(sessionlessClientProvider)),
  name: 'LichessAnalysisRepositoryProvider',
);

/// Gets analyses made by others from the public API of lichess.org.
///
/// All the requests are anonymous.
class const LichessAnalysisRepository(final Client _client) {
  /// The evaluation of [position] in the database of Lichess, null if it does not have it.
  Future<PositionEval?> getCloudEval(Position position, Variant variant) async {
    try {
      return await _client.readJson(
        lichessUri('/api/cloud-eval', {
          'fen': position.fen,
          'multiPv': '1',
          if (variant != Variant.standard && variant != Variant.fromPosition)
            'variant': variant.name,
        }),
        mapper: (json) {
          final line = (json['pvs'] as List<dynamic>).first as Map<String, dynamic>;
          return PositionEval(
            cp: line['cp'] as int?,
            mate: line['mate'] as int?,
            pv: (line['moves'] as String).split(' '),
          );
        },
      );
    } on ServerException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }

  /// Imports a game to lichess.org, where anyone with its address can see it, and returns its id.
  ///
  /// A game that was already imported keeps its id.
  Future<GameId> importGame(String pgn) => _client.postReadJson(
    lichessUri('/api/import'),
    headers: {'Accept': 'application/json'},
    body: {'pgn': pgn},
    mapper: (json) => GameId((json['id'] as String).substring(0, 8)),
  );

  /// The computer analysis of a game of lichess.org, null if nobody requested one yet.
  Future<StoredAnalysis?> getAnalysis(GameId lichessId, {required int moveCount}) async {
    assert(!lichessId.isLocal);
    final body = await _client.read(
      lichessUri('/game/export/$lichessId', {'clocks': '0', 'accuracy': '1', 'literate': '0'}),
      headers: {'Accept': 'application/json'},
    );
    final analysis = StoredAnalysis.fromLichessExport(
      jsonDecode(body) as Map<String, dynamic>,
      engine: 'lichess.org',
    );
    // While the server is working, the export has the moves analyzed so far. The last one may be
    // missing for good, when it is a checkmate.
    if (analysis == null || analysis.moves.length < moveCount - 1) return null;
    return analysis;
  }
}
