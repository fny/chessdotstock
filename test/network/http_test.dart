import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:logging/logging.dart';

import '../test_container.dart';
import 'fake_http_client_factory.dart';

void main() {
  setUp(() {
    FakeClient.reset();
  });

  group('SessionlessClient', () {
    test('read methods throw ServerException on status code >= 400', () async {
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => FakeClient());
          }),
        },
      );
      final client = container.read(sessionlessClientProvider);
      for (final method in [
        client.read,
        client.readBytes,
        (Uri url) => client.readJson(url, mapper: (json) => json),
      ]) {
        expect(
          () => method(Uri.https('example.org', '/will/return/500')),
          throwsA(isA<ServerException>().having((e) => e.statusCode, 'statusCode', 500)),
        );
        expect(
          () => method(Uri.https('example.org', '/will/return/503')),
          throwsA(isA<ServerException>().having((e) => e.statusCode, 'statusCode', 503)),
        );
        expect(
          () => method(Uri.https('example.org', '/will/return/400')),
          throwsA(isA<ServerException>().having((e) => e.statusCode, 'statusCode', 400)),
        );
        expect(
          () => method(Uri.https('example.org', '/will/return/404')),
          throwsA(isA<ServerException>().having((e) => e.statusCode, 'statusCode', 404)),
        );
        expect(
          () => method(Uri.https('example.org', '/will/return/401')),
          throwsA(isA<ServerException>().having((e) => e.statusCode, 'statusCode', 401)),
        );
        expect(
          () => method(Uri.https('example.org', '/will/return/403')),
          throwsA(isA<ServerException>().having((e) => e.statusCode, 'statusCode', 403)),
        );
      }
    });

    test('other methods do not throw on status code >= 400', () async {
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => FakeClient());
          }),
        },
      );
      final client = container.read(sessionlessClientProvider);
      for (final method in [client.get, client.post, client.put, client.patch, client.delete]) {
        expect(() => method(Uri.https('example.org', '/will/return/500')), returnsNormally);
        expect(() => method(Uri.https('example.org', '/will/return/503')), returnsNormally);
        expect(() => method(Uri.https('example.org', '/will/return/400')), returnsNormally);
        expect(() => method(Uri.https('example.org', '/will/return/404')), returnsNormally);
        expect(() => method(Uri.https('example.org', '/will/return/401')), returnsNormally);
        expect(() => method(Uri.https('example.org', '/will/return/403')), returnsNormally);
      }
    });

    test('socket and tls errors do not throw ClientException', () async {
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => FakeClient());
          }),
        },
      );
      final client = container.read(sessionlessClientProvider);
      expect(
        () => client.get(Uri.https('example.org', '/will/throw/socket/exception')),
        throwsA(isA<SocketException>().having((e) => e.message, 'message', 'no internet')),
      );
      expect(
        () => client.get(Uri.https('example.org', '/will/throw/tls/exception')),
        throwsA(isA<TlsException>().having((e) => e.message, 'message', 'tls error')),
      );
    });

    test('failed JSON parsing will throw ClientException', () async {
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => FakeClient());
          }),
        },
      );
      final client = container.read(sessionlessClientProvider);
      expect(
        () => client.readJson(
          Uri.https('example.org', '/will/return/204'),
          mapper: (json) {
            return json;
          },
        ),
        throwsA(
          isA<http.ClientException>().having(
            (e) => e.message,
            'message',
            'Could not read JSON object as Map<String, dynamic>: expected an object.',
          ),
        ),
      );
    });
  });

  group('SessionlessClient user agent', () {
    for (final (name, provider) in [('sessionlessClientProvider', sessionlessClientProvider)]) {
      Future<String?> sentUserAgent(Uri url) async {
        final container = await makeContainer(
          overrides: {
            httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
              return FakeHttpClientFactory(() => FakeClient());
            }),
          },
        );
        await container.read(provider).get(url);
        return FakeClient.verifyRequests().single.headers['User-Agent'];
      }

      test('$name sends the full user agent to the main lichess server', () async {
        expect(
          await sentUserAgent(lichessUri('/test')),
          'ChessDotStock/0.0.0 as:anon sri:test-sri',
        );
      });

      test('$name sends only the app version to another host', () async {
        expect(await sentUserAgent(Uri.https('www.youtube.com', '/oembed')), 'ChessDotStock/0.0.0');
      });
    }
  });

  group('SessionlessClient logging', () {
    Future<List<LogRecord>> warningsWhenThrowing(Exception exception) async {
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => MockClient((_) => Future.error(exception)));
          }),
        },
      );
      final records = <LogRecord>[];
      final subscription = Logger.root.onRecord.listen(records.add);
      addTearDown(subscription.cancel);

      await expectLater(
        container
            .read(sessionlessClientProvider)
            .get(Uri.https('explorer.lichess.org', '/masters')),
        throwsA(same(exception)),
      );
      return records.where((record) => record.level >= Level.WARNING).toList();
    }

    test('does not log an aborted request as a failure', () async {
      expect(await warningsWhenThrowing(http.RequestAbortedException()), isEmpty);
    });

    test('logs a failed request as a warning', () async {
      expect(await warningsWhenThrowing(const SocketException('no network')), hasLength(1));
    });
  });

  group('kQuietRequestHeader', () {
    test('is stripped before the request is sent', () async {
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => FakeClient());
          }),
        },
      );
      final client = container.read(sessionlessClientProvider);
      await client.head(
        Uri.https('www.gstatic.com', '/generate_204'),
        headers: const {kQuietRequestHeader: '1'},
      );
      final requests = FakeClient.verifyRequests();
      expect(requests.first.headers.containsKey(kQuietRequestHeader), isFalse);
    });
  });

  group('downloadFile', () {
    Future<File> targetFile() async {
      final tempDir = await Directory.systemTemp.createTemp('download_test_');
      addTearDown(() => tempDir.delete(recursive: true));
      return File('${tempDir.path}/file.bin');
    }

    test('saves the file when the whole body arrives', () async {
      final file = await targetFile();
      final client = MockClient((request) async => http.Response('hello', 200));

      final result = await downloadFile(client, Uri.parse('https://example.org/file'), file);

      expect(result, isTrue);
      expect(await file.readAsString(), 'hello');
    });

    test('deletes the partial file when the body is truncated', () async {
      final file = await targetFile();
      final client = MockClient.streaming((request, bodyStream) async {
        return http.StreamedResponse(
          Stream<List<int>>.fromIterable([utf8.encode('hel')]),
          200,
          contentLength: 5,
        );
      });

      final result = await downloadFile(client, Uri.parse('https://example.org/file'), file);

      expect(result, isFalse);
      expect(await file.exists(), isFalse);
    });

    test('deletes the partial file when the stream fails', () async {
      final file = await targetFile();
      final client = MockClient.streaming((request, bodyStream) async {
        final controller = StreamController<List<int>>();
        controller.add(utf8.encode('hel'));
        controller.addError(const SocketException('connection reset'));
        unawaited(controller.close());
        return http.StreamedResponse(controller.stream, 200);
      });

      final result = await downloadFile(client, Uri.parse('https://example.org/file'), file);

      expect(result, isFalse);
      expect(await file.exists(), isFalse);
    });

    test('writes nothing when the server answers with an error', () async {
      final file = await targetFile();
      final client = MockClient((request) async => http.Response('nope', 404));

      final result = await downloadFile(client, Uri.parse('https://example.org/file'), file);

      expect(result, isFalse);
      expect(await file.exists(), isFalse);
    });

    test('returns false when the request throws', () async {
      final file = await targetFile();
      final client = MockClient((request) async => throw const SocketException('no route'));

      final result = await downloadFile(client, Uri.parse('https://example.org/file'), file);

      expect(result, isFalse);
      expect(await file.exists(), isFalse);
    });
  });
}

class FakeClient() extends http.BaseClient {
  static List<http.BaseRequest> _requests = [];

  static List<http.BaseRequest> verifyRequests() {
    final result = _requests;
    _requests = [];
    return result;
  }

  static void reset() {
    _requests = [];
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    _requests.add(request);

    return _responseBasedOnPath(request, request.finalize());
  }

  Future<http.StreamedResponse> _responseBasedOnPath(
    http.BaseRequest request,
    http.ByteStream bodyStream,
  ) async {
    switch (request.url.path) {
      case '/will/throw/socket/exception':
        throw const SocketException('no internet');
      case '/will/throw/tls/exception':
        throw const TlsException('tls error');
      case '/will/return/500':
        return http.StreamedResponse(_streamBody('500'), 500);
      case '/will/return/503':
        return http.StreamedResponse(_streamBody('503'), 503);
      case '/will/return/400':
        return http.StreamedResponse(_streamBody('400'), 400);
      case '/will/return/404':
        return http.StreamedResponse(_streamBody('404'), 404);
      case '/will/return/401':
        return http.StreamedResponse(_streamBody('401'), 401);
      case '/will/return/403':
        return http.StreamedResponse(_streamBody('403'), 403);
      case '/will/return/204':
        return http.StreamedResponse(_streamBody('204'), 204);
      case '/will/return/split/ndjson':
        final body = utf8.encode('{"id":"a"}\n{"id":"b"}\n');
        return http.StreamedResponse(
          Stream<List<int>>.fromIterable([
            body.sublist(0, 6),
            body.sublist(6, 12),
            body.sublist(12),
          ]),
          200,
        );
      case '/will/return/coalesced/ndjson':
        return http.StreamedResponse(_streamBody('{"id":"a"}\n{"id":"b"}\n'), 200);
      case '/will/return/301':
        return http.StreamedResponse(_streamBody('301'), 301);
      default:
        return http.StreamedResponse(_streamBody('''{"result": "ok"}'''), 200);
    }
  }
}

Stream<List<int>> _streamBody(String body) => Stream.value(utf8.encode(body));
