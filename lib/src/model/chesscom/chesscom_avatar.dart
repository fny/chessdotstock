import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_repository.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_storage.dart';
import 'package:logging/logging.dart';

/// How long a picture is used before looking for a new one.
const _kMaxAge = Duration(days: 1);

final _logger = Logger('ChessComAvatar');

/// A provider for the picture of a chess.com player, null if it could not be downloaded.
final chessComAvatarProvider = AsyncNotifierProvider.autoDispose
    .family<ChessComAvatar, Uint8List?, String>(ChessComAvatar.new, name: 'ChessComAvatarProvider');

/// Gives the stored picture right away, and replaces it afterwards if it is old.
class ChessComAvatar(final String username) extends AsyncNotifier<Uint8List?> {
  @override
  Future<Uint8List?> build() async {
    final storage = await ref.watch(chessComStorageProvider.future);
    final stored = await storage.getAvatar(username);
    if (stored == null) return await _download(storage);
    if (DateTime.now().difference(stored.fetchedAt) > _kMaxAge) unawaited(_refresh(storage));
    return stored.data;
  }

  Future<void> _refresh(ChessComStorage storage) async {
    final data = await _download(storage);
    if (data != null && ref.mounted) state = AsyncData(data);
  }

  Future<Uint8List?> _download(ChessComStorage storage) async {
    try {
      final data = await ref.read(chessComRepositoryProvider).getAvatar(username);
      if (ref.mounted) await storage.saveAvatar(username, data);
      return data;
    } catch (e) {
      _logger.info('Could not get the picture of a player: $e');
      return null;
    }
  }
}
