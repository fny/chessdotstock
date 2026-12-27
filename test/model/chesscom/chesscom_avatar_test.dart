import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_avatar.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_storage.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../network/fake_http_client_factory.dart';
import '../../test_container.dart';

void main() {
  sqfliteFfiInit();

  final requests = <String>[];
  late Database db;

  setUp(() async {
    requests.clear();
    db = await openChessComDatabase(databaseFactoryFfiNoIsolate, inMemoryDatabasePath);
    addTearDown(db.close);
  });

  Future<ProviderContainer> makeTestContainer({
    String? avatar,
    int refusals = 0,
    bool isOffline = false,
  }) {
    var refused = 0;
    final client = MockClient((request) async {
      requests.add(request.url.toString());
      if (isOffline) throw http.ClientException('No internet');
      if (request.url.host == 'api.chess.com') {
        return http.Response(jsonEncode({'username': 'hero', 'avatar': ?avatar}), 200);
      }
      if (refused++ < refusals) return http.Response('', 403);
      return http.Response.bytes(utf8.encode(request.url.pathSegments.last), 200);
    });
    return makeContainer(
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) => FakeHttpClientFactory(() => client),
        ),
        chessComDatabaseProvider: chessComDatabaseProvider.overrideWith((ref) => db),
      },
    );
  }

  Future<String?> read(ProviderContainer container) async {
    final subscription = container.listen(chessComAvatarProvider('Hero'), (_, _) {});
    addTearDown(subscription.close);
    final data = await container.read(chessComAvatarProvider('Hero').future);
    return data == null ? null : utf8.decode(data);
  }

  test('downloads the picture once', () async {
    const url = 'https://images.example.com/hero.jpeg';
    expect(await read(await makeTestContainer(avatar: url)), 'hero.jpeg');
    expect(requests, ['https://api.chess.com/pub/player/hero', url]);

    requests.clear();
    expect(await read(await makeTestContainer(isOffline: true)), 'hero.jpeg');
    expect(requests, isEmpty);
  });

  test('uses the default picture of chess.com for a player without one', () async {
    expect(await read(await makeTestContainer()), startsWith('noavatar'));
    expect(requests.last, startsWith('https://www.chess.com/'));
  });

  test('tries again when the picture is refused, and gives up after that', () async {
    const url = 'https://images.example.com/hero.jpeg';
    expect(await read(await makeTestContainer(avatar: url, refusals: 2)), isNull);
    expect(await read(await makeTestContainer(avatar: url, refusals: 1)), 'hero.jpeg');
  });

  test('replaces an old picture', () async {
    await ChessComStorage(db).saveAvatar('hero', Uint8List.fromList(utf8.encode('old')));
    await db.update('avatar', {'fetchedAt': 0});

    final container = await makeTestContainer(avatar: 'https://images.example.com/new.png');
    expect(await read(container), 'old');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(await read(container), 'new.png');
  });

  test('adds the pictures to the database of an older version', () async {
    final path = '${await databaseFactoryFfi.getDatabasesPath()}/avatar_upgrade_test.db';
    await databaseFactoryFfi.deleteDatabase(path);
    addTearDown(() => databaseFactoryFfi.deleteDatabase(path));
    final old = await openChessComDatabase(databaseFactoryFfi, path);
    await old.execute('DROP TABLE avatar');
    await old.insert('lichess_import', {'id': 'a', 'lichessId': 'b'});
    await old.setVersion(1);
    await old.close();

    final upgraded = await openChessComDatabase(databaseFactoryFfi, path);
    addTearDown(upgraded.close);
    final storage = ChessComStorage(upgraded);
    await storage.saveAvatar('hero', Uint8List(3));
    expect((await storage.getAvatar('hero'))?.data, hasLength(3));
    expect(await upgraded.query('lichess_import'), hasLength(1));
  });
}
