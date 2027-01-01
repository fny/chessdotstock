import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' show Client;
import 'package:lichess_mobile/src/model/chesscom/lila_analysis.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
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
}
