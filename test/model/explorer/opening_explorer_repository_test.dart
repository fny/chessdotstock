import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/explorer/opening_explorer.dart';
import 'package:lichess_mobile/src/model/explorer/opening_explorer_repository.dart';

import '../../test_container.dart';
import '../../test_helpers.dart';

void main() {
  group('OpeningExplorerRepository.getMasterDatabase', () {
    test('parse json', () async {
      const response = '''
{
  "white": 834333,
  "draws": 1085272,
  "black": 600303,
  "moves": [
    {
      "uci": "e2e4",
      "san": "e4",
      "averageRating": 2399,
      "white": 372266,
      "draws": 486092,
      "black": 280238,
      "game": null
    },
    {
      "uci": "d2d4",
      "san": "d4",
      "averageRating": 2414,
      "white": 302160,
      "draws": 397224,
      "black": 209077,
      "game": null
    }
  ],
  "topGames": [
    {
      "uci": "d2d4",
      "id": "QR5UbqUY",
      "winner": null,
      "black": {
        "name": "Caruana, F.",
        "rating": 2818
      },
      "white": {
        "name": "Carlsen, M.",
        "rating": 2882
      },
      "year": 2019,
      "month": "2019-08"
    },
    {
      "uci": "e2e4",
      "id": "Sxov6E94",
      "winner": "white",
      "black": {
        "name": "Carlsen, M.",
        "rating": 2882
      },
      "white": {
        "name": "Caruana, F.",
        "rating": 2818
      },
      "year": 2019,
      "month": "2019-08"
    }
  ],
  "opening": null
}
      ''';

      final mockClient = MockClient((request) {
        if (request.url.path == '/masters') {
          expect(request.url.queryParameters.containsKey('variant'), isFalse);
          return mockResponse(response, 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);

      final repo = container.read(openingExplorerRepositoryProvider);

      final result = await repo.getMasterDatabase('fen');
      expect(result, isA<OpeningExplorerEntry>());
      expect(result.moves.length, 2);
      expect(result.topGames, isNotNull);
      expect(result.topGames!.length, 2);
    });
  });

  group('OpeningExplorerRepository date range', () {
    const emptyEntry = '{"white": 0, "draws": 0, "black": 0, "moves": [], "opening": null}';

    test('masters sends years', () async {
      final mockClient = MockClient((request) {
        expect(request.url.queryParameters['since'], '1990');
        expect(request.url.queryParameters['until'], '2005');
        return mockResponse(emptyEntry, 200);
      });

      final container = await lichessClientContainer(mockClient);
      final repo = container.read(openingExplorerRepositoryProvider);

      await repo.getMasterDatabase(
        'fen',
        since: DateTime.utc(1990, 4),
        until: DateTime.utc(2005, 9),
      );
    });

    test('omits unset bounds', () async {
      final mockClient = MockClient((request) {
        expect(request.url.queryParameters.containsKey('since'), isFalse);
        expect(request.url.queryParameters.containsKey('until'), isFalse);
        return mockResponse(emptyEntry, 200);
      });

      final container = await lichessClientContainer(mockClient);
      final repo = container.read(openingExplorerRepositoryProvider);

      await repo.getMasterDatabase('fen');
    });
  });
}
