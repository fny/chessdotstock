import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cupertino_http/cupertino_http.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart'
    show
        AbortableRequest,
        BaseClient,
        BaseRequest,
        BaseResponse,
        Client,
        ClientException,
        Request,
        RequestAbortedException,
        Response,
        StreamedResponse;
import 'package:http/io_client.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/preloaded_data.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/utils/json.dart';
import 'package:logging/logging.dart';
import 'package:package_info_plus/package_info_plus.dart';

final _logger = Logger('HttpClient');

const _maxCacheSize = 2 * 1024 * 1024;

/// Request header marking a request whose failure is expected and must not pollute the logs.
///
/// The connectivity checks run precisely when the device may be offline, so their requests fail
/// as a matter of course; logging each failure as a warning only buries the records that matter.
/// A request carrying this header is logged at [Level.FINEST] instead. The header is stripped
/// before the request goes out, so it never reaches the server.
const kQuietRequestHeader = 'x-quiet-request';

bool guessIsUnsecureSchemeFromHost(String host) {
  return host.startsWith('localhost') || host.startsWith('10.') || host.startsWith('192.168.');
}

/// Creates a Uri pointing to lichess server with the given unencoded path and query parameters.
Uri lichessUri(String unencodedPath, [Map<String, dynamic>? queryParameters]) =>
    guessIsUnsecureSchemeFromHost(kLichessHost)
    ? Uri.http(kLichessHost, unencodedPath, queryParameters)
    : Uri.https(kLichessHost, unencodedPath, queryParameters);

/// Creates the Uri of the lichess page of the game [id], seen from [orientation] if given.
Uri lichessGameUri(GameId id, {Side? orientation}) =>
    lichessUri(orientation != null ? '/game/$id/${orientation.name}' : '/game/$id');

/// The host of the lichess main server, without the port part.
///
/// Other lichess services, such as the opening explorer, the tablebase or the
/// CDN, are served by different hosts.
final _lichessMainHost = lichessUri('/').host;

/// Creates the appropriate http client for the platform.
///
/// Do not use directly, use [sessionlessClientProvider] instead.
class const HttpClientFactory({final Client Function(Client client)? wrapper}) {
  Client _createClient() {
    const userAgent = 'ChessDotStock';
    if (Platform.isIOS || Platform.isMacOS) {
      try {
        // An ephemeral session never writes its cache to disk.
        final config = URLSessionConfiguration.ephemeralSessionConfiguration()
          ..cache = URLCache.withCapacity(memoryCapacity: _maxCacheSize)
          ..httpAdditionalHeaders = {'User-Agent': userAgent};
        return CupertinoClient.fromSessionConfiguration(config);
      } catch (_) {
        // The client of `dart:io` works everywhere.
      }
    }
    return IOClient(HttpClient()..userAgent = userAgent);
  }

  /// Creates a client.
  Client call() {
    final client = _createClient();
    return wrapper?.call(client) ?? client;
  }
}

/// The global [HttpClientFactory] provider.
final httpClientFactoryProvider = Provider<HttpClientFactory>(
  (Ref ref) => HttpClientFactory(wrapper: (client) => wrapWithCallbacks(ref, client)),
);

/// Wraps [client] in the callback of the clients created by [httpClientFactoryProvider], which
/// tells [ConnectivityChangesNotifier] about every response received.
///
/// Exposed so that tests overriding [httpClientFactoryProvider] can still go through it.
@visibleForTesting
Client wrapWithCallbacks(Ref ref, Client client) => _RegisterCallbackClient(
  client,
  onResponse: (response) {
    if (ref.mounted && ref.read(connectivityChangesProvider.exists)) {
      ref.read(connectivityChangesProvider.notifier).onHttpResponse(response.request?.url);
    }
  },
);

/// The http client for external hosts.
///
/// Only the main lichess server gets the full user agent: see [SessionlessClient].
///
/// Only one instance of this client is created and kept alive for the whole app.
final sessionlessClientProvider = Provider<SessionlessClient>((Ref ref) {
  final preloadedData = ref.read(preloadedDataProvider).requireValue;
  final client = SessionlessClient(
    ref.read(httpClientFactoryProvider)(),
    packageInfo: preloadedData.packageInfo,
    deviceInfo: preloadedData.deviceInfo,
    sri: preloadedData.sri,
  );
  ref.onDispose(() => client.close());
  return client;
}, name: 'SessionlessHttpClientProvider');

/// Creates a user-agent string with the app version, build number and device info.
String makeUserAgent(PackageInfo info, BaseDeviceInfo deviceInfo, String sri) {
  final base = 'ChessDotStock/${info.version} as:anon sri:$sri';

  if (deviceInfo is IosDeviceInfo) {
    return '$base os:iOS/${deviceInfo.systemVersion} dev:${deviceInfo.model}';
  }

  return base;
}

/// Downloads a file from the given [url] and saves it to the [file].
///
/// Returns true if the download was successful, false otherwise. A download that fails halfway
/// through leaves nothing behind: the partial file is deleted, so that a later attempt starts from
/// a clean slate instead of finding a file that looks downloaded but is truncated.
Future<bool> downloadFile(
  Client client,
  Uri url,
  File file, {
  int? expectedLength,
  void Function(int received, int length)? onProgress,
}) async {
  _logger.fine('Downloading $url to ${file.path}');

  Future<bool> discard(String reason, [Object? error, StackTrace? stackTrace]) async {
    _logger.warning('Download of $url failed: $reason', error, stackTrace);
    try {
      if (await file.exists()) await file.delete();
    } catch (e, st) {
      _logger.warning('Could not delete the incomplete ${file.path}:', e, st);
    }
    return false;
  }

  final StreamedResponse response;
  try {
    response = await client.send(Request('GET', url));
  } catch (e, st) {
    return await discard('the request failed', e, st);
  }

  if (response.statusCode != 200) {
    // The body is an error page, not the file we asked for.
    await response.stream.drain<void>().catchError((Object _) {});
    return await discard('unexpected status ${response.statusCode}');
  }

  final sink = file.openWrite();

  int received = 0;
  final contentLength = response.contentLength;
  final totalLength = contentLength ?? expectedLength;

  Object? failure;
  StackTrace? failureStackTrace;

  try {
    await response.stream
        .map((s) {
          received += s.length;
          if (totalLength != null && totalLength > 0) {
            onProgress?.call(received, totalLength);
          }
          return s;
        })
        .pipe(sink);
  } catch (e, st) {
    failure = e;
    failureStackTrace = st;
  } finally {
    // Closing the sink is what actually flushes the bytes to disk, so its failure is a download
    // failure, not a detail to log and forget.
    try {
      await sink.flush();
      await sink.close();
    } catch (e, st) {
      failure ??= e;
      failureStackTrace ??= st;
    }
  }

  if (failure != null) {
    return await discard('the file could not be written', failure, failureStackTrace);
  }

  // Fewer bytes than announced means the body was cut short. More is not an error: a client that
  // transparently decompresses the body reports the compressed length here.
  if (contentLength != null && received < contentLength) {
    return await discard('got $received bytes out of $contentLength');
  }

  final int length;
  try {
    length = await file.length();
  } catch (e, st) {
    return await discard('the file could not be read back', e, st);
  }

  if (length != received) {
    return await discard('only $length bytes of $received made it to disk');
  }

  return length > 0;
}

/// A [Client] that calls [onResponse] after each response.
class _RegisterCallbackClient(
  final Client _inner, {
  required final void Function(BaseResponse response) onResponse,
}) extends BaseClient {
  @override
  Future<StreamedResponse> send(BaseRequest request) async {
    final response = await _inner.send(request);
    onResponse(response);
    return response;
  }
}

/// The HTTP client of the app: it has no session, as there is no account.
///
/// * Sets the user-agent header. The main lichess server gets the app version, the SRI and the device
/// info. Any other host gets the app version only, because the SRI identifies the installation.
/// * Logs all requests and responses with status code >= 400.
class SessionlessClient(
  final Client _inner, {
  required PackageInfo packageInfo,
  required BaseDeviceInfo deviceInfo,
  required String sri,
}) implements Client {
  final String _lichessUserAgent = makeUserAgent(packageInfo, deviceInfo, sri);
  final String _externalUserAgent = 'ChessDotStock/${packageInfo.version}';

  @override
  Future<StreamedResponse> send(BaseRequest request) async {
    request.headers['User-Agent'] = request.url.host == _lichessMainHost
        ? _lichessUserAgent
        : _externalUserAgent;

    final quiet = request.headers.remove(kQuietRequestHeader) != null;

    _logger.log(
      quiet ? Level.FINEST : Level.INFO,
      '${request.method} ${request.url} ${request.headers['User-Agent']}',
    );

    try {
      final response = await _inner.send(request);

      _logIfError(response, quiet: quiet);

      return response;
    } on RequestAbortedException {
      _logger.fine('Request to ${request.url} aborted.');
      rethrow;
    } catch (e, st) {
      _logger.log(quiet ? Level.FINEST : Level.WARNING, 'Request to ${request.url} failed:', e, st);
      rethrow;
    }
  }

  void _logIfError(BaseResponse response, {required bool quiet}) {
    if (response.request != null && response.statusCode >= 400) {
      final request = response.request!;
      final method = request.method;
      final url = request.url;
      _logger.log(
        quiet ? Level.FINEST : Level.WARNING,
        '$method $url responded with status ${response.statusCode} ${response.reasonPhrase}',
      );
    }
  }

  @override
  void close() {
    _inner.close();
  }

  @override
  Future<Response> head(Uri url, {Map<String, String>? headers}) =>
      _sendUnstreamed('HEAD', url, headers);

  @override
  Future<Response> get(Uri url, {Map<String, String>? headers}) =>
      _sendUnstreamed('GET', url, headers);

  @override
  Future<Response> post(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) => _sendUnstreamed('POST', url, headers, body, encoding);

  @override
  Future<Response> put(Uri url, {Map<String, String>? headers, Object? body, Encoding? encoding}) =>
      _sendUnstreamed('PUT', url, headers, body, encoding);

  @override
  Future<Response> patch(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) => _sendUnstreamed('PATCH', url, headers, body, encoding);

  @override
  Future<Response> delete(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) => _sendUnstreamed('DELETE', url, headers, body, encoding);

  @override
  Future<String> read(Uri url, {Map<String, String>? headers}) async {
    final response = await get(url, headers: headers);
    _checkResponseSuccess(url, response);
    return response.body;
  }

  @override
  Future<Uint8List> readBytes(Uri url, {Map<String, String>? headers}) async {
    final response = await get(url, headers: headers);
    _checkResponseSuccess(url, response);
    return response.bodyBytes;
  }

  /// Sends a non-streaming [Request] and returns a non-streaming [Response].
  Future<Response> _sendUnstreamed(
    String method,
    Uri url,
    Map<String, String>? headers, [
    Object? body,
    Encoding? encoding,
  ]) async {
    final request = Request(method, url);

    if (headers != null) request.headers.addAll(headers);
    if (encoding != null) request.encoding = encoding;
    if (body != null) {
      if (body is String) {
        request.body = body;
      } else if (body is List) {
        request.bodyBytes = body.cast<int>();
      } else if (body is Map) {
        request.bodyFields = body.cast<String, String>();
      } else {
        throw ArgumentError('Invalid request body "$body".');
      }
    }

    return await Response.fromStream(await send(request));
  }
}

/// An exception thrown when the server responds with a status code >= 400.
class ServerException(
  final int statusCode,
  super.message,
  Uri super.url,
  final Map<String, dynamic>? jsonError,
) extends ClientException;

/// Throws an error if [response] is not successful.
void _checkResponseSuccess(Uri url, Response response) {
  if (response.statusCode < 400) return;
  var message = 'Request to $url failed with status ${response.statusCode}';
  Map<String, dynamic>? jsonError;
  if (response.body.isNotEmpty) {
    try {
      final json = jsonDecode(response.body);
      if (json is Map<String, dynamic>) {
        jsonError = json;
        if (json.containsKey('error')) {
          message = '$message: ${json['error']}';
        }
      }
    } catch (_) {
      message = '$message: ${response.body}';
    }
  }
  throw ServerException(response.statusCode, message, url, jsonError);
}

/// Resolves a [url] without a host, such as `Uri(path: '/api/account')`, against the lichess server.
Uri _resolveLichessUri(Uri url) =>
    url.host.isNotEmpty ? url : lichessUri(url.path, url.hasQuery ? url.queryParameters : null);

extension ClientExtension on Client {
  /// Sends an HTTP GET request with the given headers to the given URL and returns a [Future<Response>] that completes to the response.
  ///
  /// Throws a [ServerException] if the response doesn't have a success status code.
  Future<Response> readResponse(Uri url, {Map<String, String>? headers}) async {
    final response = await get(url, headers: headers);
    _checkResponseSuccess(url, response);
    return response;
  }

  /// Sends an HTTP GET request with the given headers to the given URL and
  /// returns a Future that completes to the body of the response as a JSON object
  /// mapped to [T].
  ///
  /// The request is aborted when [abortTrigger] completes, throwing a [RequestAbortedException].
  ///
  /// Throws a [ServerException] if the response doesn't have a success status code.
  /// Throws a [ClientException] if the response JSON body can't be decoded.
  Future<T> readJson<T>(
    Uri url, {
    Map<String, String>? headers,
    required T Function(Map<String, dynamic>) mapper,
    Future<void>? abortTrigger,
  }) async {
    final request = AbortableRequest('GET', _resolveLichessUri(url), abortTrigger: abortTrigger);
    if (headers != null) request.headers.addAll(headers);
    final response = await Response.fromStream(await send(request));
    _checkResponseSuccess(url, response);
    final json = jsonUtf8Decoder.convert(response.bodyBytes);
    if (json is! Map<String, dynamic>) {
      _logger.severe('Could not read JSON object as $T: expected an object.');
      throw ClientException('Could not read JSON object as $T: expected an object.', url);
    }
    try {
      return mapper(json);
    } catch (e, st) {
      _logger.severe('Could not read JSON object as $T:', e, st);
      throw ClientException('Could not read JSON object as $T: $e\n$st', url);
    }
  }

  /// Sends an HTTP POST request with the given headers and body to the given URL and
  /// returns a Future that completes to the body of the response as a JSON object
  /// mapped to [T].
  ///
  /// Throws a [ServerException] if the response doesn't have a success status code.
  /// Throws a [ClientException] if the response JSON body can't be decoded.
  Future<T> postReadJson<T>(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
    required T Function(Map<String, dynamic>) mapper,
  }) async {
    final response = await post(url, headers: headers, body: body, encoding: encoding);
    _checkResponseSuccess(url, response);
    final json = jsonUtf8Decoder.convert(response.bodyBytes);
    if (json is! Map<String, dynamic>) {
      _logger.severe('Could not read json object as $T: expected an object.');
      throw ClientException('Could not read json object as $T: expected an object.', url);
    }
    try {
      return mapper(json);
    } catch (e, st) {
      _logger.severe('Could not read json as $T:', e, st);
      throw ClientException('Could not read json as $T: $e', url);
    }
  }
}
