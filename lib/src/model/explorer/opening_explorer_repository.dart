import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/explorer/opening_explorer.dart';
import 'package:lichess_mobile/src/model/explorer/opening_explorer_preferences.dart';
import 'package:lichess_mobile/src/network/http.dart';

final openingExplorerProvider = AsyncNotifierProvider.autoDispose
    .family<OpeningExplorer, OpeningExplorerEntry, String>(
      OpeningExplorer.new,
      name: 'OpeningExplorerProvider',
    );

class OpeningExplorer(final String fen) extends AsyncNotifier<OpeningExplorerEntry> {
  @override
  Future<OpeningExplorerEntry> build() async {
    final abort = Completer<void>();
    ref.onDispose(() {
      abort.complete();
    });

    final prefs = ref.watch(openingExplorerPreferencesProvider);
    return await ref
        .read(openingExplorerRepositoryProvider)
        .getMasterDatabase(
          fen,
          since: prefs.masterDb.since,
          until: prefs.masterDb.until,
          abortTrigger: abort.future,
        );
  }
}

/// A provider for [OpeningExplorerRepository].
final openingExplorerRepositoryProvider = Provider<OpeningExplorerRepository>((Ref ref) {
  return OpeningExplorerRepository(client: ref.watch(sessionlessClientProvider));
}, name: 'OpeningExplorerRepositoryProvider');

const _kMasterRequestTimeout = Duration(seconds: 15);

Uri _explorerUri(String path, [Map<String, dynamic>? queryParameters]) =>
    kLichessOpeningExplorerHost.startsWith('localhost') ||
        kLichessOpeningExplorerHost.startsWith('10.') ||
        kLichessOpeningExplorerHost.startsWith('192.168.')
    ? Uri.http(kLichessOpeningExplorerHost, path, queryParameters)
    : Uri.https(kLichessOpeningExplorerHost, path, queryParameters);

class const OpeningExplorerRepository({required final Client client}) {
  Future<OpeningExplorerEntry> getMasterDatabase(
    String fen, {
    DateTime? since,
    DateTime? until,
    Future<void>? abortTrigger,
  }) {
    return client
        .readJson(
          _explorerUri('/masters', {
            'source': 'mobile',
            'fen': fen,
            if (since != null) 'since': since.year.toString(),
            if (until != null) 'until': until.year.toString(),
          }),
          mapper: OpeningExplorerEntry.fromJson,
          abortTrigger: abortTrigger,
        )
        .timeout(_kMasterRequestTimeout);
  }
}
