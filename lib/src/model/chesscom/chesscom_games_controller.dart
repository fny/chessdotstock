import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_game.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_repository.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_storage.dart';
import 'package:logging/logging.dart';

part 'chesscom_games_controller.freezed.dart';

final _logger = Logger('ChessComGamesController');

/// How many games there should be on the first page, if the player has that many.
const _kMinFirstPage = 20;

/// The most months to fetch at once, when they have no games to show.
const _kMaxMonthsPerPage = 6;

/// A provider for the games of a chess.com player, newest first.
final chessComGamesControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ChessComGamesController, ChessComGamesState, String>(
      ChessComGamesController.new,
      name: 'ChessComGamesControllerProvider',
      retry: (_, _) => null,
    );

class ChessComGamesController(final String username) extends AsyncNotifier<ChessComGamesState> {
  @override
  Future<ChessComGamesState> build() async {
    final storage = await ref.watch(chessComStorageProvider.future);

    List<ChessComMonth> months;
    var isOffline = false;
    try {
      months = await ref.read(chessComRepositoryProvider).getMonths(username);
      await storage.saveMonths(username, months);
    } on ChessComPlayerNotFound {
      rethrow;
    } on Exception catch (e) {
      _logger.warning('Could not get the months of games, using the stored ones: $e');
      months = await storage.getMonths(username);
      if (months.isEmpty) rethrow;
      isOffline = true;
    }

    final loaded = await _loadMonths(
      ChessComGamesState(remainingMonths: IList(months), isOffline: isOffline),
      (games) => games.length >= _kMinFirstPage,
    );
    return isOffline ? loaded : loaded.copyWith(lastGameAt: await _tryGetLastGameTime());
  }

  /// The date of the last game only tells whether the lists are late: they are shown without it.
  Future<DateTime?> _tryGetLastGameTime() async {
    try {
      return await ref.read(chessComRepositoryProvider).getLastGameTime(username);
    } on Exception catch (e) {
      _logger.warning('Could not get the date of the last game: $e');
      return null;
    }
  }

  /// Loads older games, until some of them match [filter].
  Future<void> loadMore([ChessComTimeClass? filter]) async {
    final current = state.value;
    if (current == null || current.isLoadingMore || !current.hasMore) return;
    state = AsyncData(current.copyWith(isLoadingMore: true, loadMoreError: null));
    try {
      final next = await _loadMonths(
        current.copyWith(loadMoreError: null),
        (games) => games
            .skip(current.games.length)
            .any((game) => filter == null || game.timeClass == filter),
      );
      if (!ref.mounted) return;
      // New games may have come in the meantime.
      final latest = state.value ?? current;
      state = AsyncData(
        next.copyWith(
          games: _merge(next.games, latest.games),
          updatedAt: latest.updatedAt,
          isOffline: latest.isOffline,
          lastGameAt: latest.lastGameAt,
        ),
      );
    } on Exception catch (e, st) {
      _logger.warning('Could not load more games', e, st);
      if (ref.mounted) state = AsyncData(current.copyWith(loadMoreError: e));
    }
  }

  /// Looks for new games, leaving the ones on screen in place.
  Future<void> checkForNewGames() async {
    if (_isChecking || state.isLoading) return;
    final current = state.value;
    if (current == null) return ref.invalidateSelf();
    _isChecking = true;
    try {
      final months = await ref.read(chessComRepositoryProvider).getMonths(username);
      final storage = await ref.read(chessComStorageProvider.future);
      await storage.saveMonths(username, months);
      final now = DateTime.now();
      var found = const IList<ChessComGame>.empty();
      DateTime? updatedAt;
      for (final (index, month) in months.indexed) {
        if (month.isOverAt(now)) break;
        if (current.remainingMonths.contains(month)) continue;
        final list = await _getGames(month);
        found = found.addAll(list.games);
        if (index == 0) updatedAt = list.updatedAt;
      }
      final lastGameAt = await _tryGetLastGameTime();
      if (!ref.mounted) return;
      final latest = state.value ?? current;
      state = AsyncData(
        latest.copyWith(
          games: _merge(latest.games, found),
          updatedAt: updatedAt ?? latest.updatedAt,
          isOffline: false,
          lastGameAt: lastGameAt ?? latest.lastGameAt,
        ),
      );
    } on Exception catch (e) {
      _logger.warning('Could not look for new games: $e');
    } finally {
      _isChecking = false;
    }
  }

  bool _isChecking = false;

  /// The games of both lists, newest first. Those of [newer] replace the ones of [games].
  static IList<ChessComGame> _merge(IList<ChessComGame> games, IList<ChessComGame> newer) => {
    for (final game in games) game.id: game,
    for (final game in newer) game.id: game,
  }.values.toIList().sort((a, b) => b.endTime.compareTo(a.endTime));

  /// Loads the next months until [isEnough].
  Future<ChessComGamesState> _loadMonths(
    ChessComGamesState from,
    bool Function(IList<ChessComGame> games) isEnough,
  ) async {
    var current = from;
    for (var i = 0; i < _kMaxMonthsPerPage && current.hasMore; i++) {
      try {
        final list = await _getGames(current.remainingMonths.first);
        current = current.copyWith(
          games: current.games.addAll(list.games),
          // Only the first month can have new games.
          updatedAt: i == 0 && from.games.isEmpty ? list.updatedAt : current.updatedAt,
          remainingMonths: current.remainingMonths.removeAt(0),
        );
      } on Exception {
        // What was loaded before the failure is worth showing.
        if (current.games.length == from.games.length) rethrow;
        break;
      }
      if (isEnough(current.games)) break;
    }
    return current;
  }

  Future<ChessComGameList> _getGames(ChessComMonth month) async {
    final storage = await ref.read(chessComStorageProvider.future);
    if (await storage.isComplete(username, month)) {
      return (games: await storage.getGames(username, month), updatedAt: null);
    }

    final isOver = month.isOverAt(DateTime.now());
    final repository = ref.read(chessComRepositoryProvider);
    try {
      final list = await repository.getGames(username, month);
      final pgnList = isOver ? null : await _tryGetPgnGames(repository, month);
      final games = await storage.mergeGames(
        username,
        month,
        games: list.games,
        pgnGames: pgnList?.games ?? const [],
        complete: isOver,
      );
      final updates = [?list.updatedAt, ?pgnList?.updatedAt]..sort();
      return (games: games, updatedAt: isOver ? null : updates.lastOrNull);
    } on Exception catch (e) {
      final stored = await storage.getGames(username, month);
      if (stored.isEmpty) rethrow;
      _logger.warning('Could not refresh the games of ${month.key}, using the stored ones: $e');
      return (games: stored, updatedAt: null);
    }
  }

  /// The PGN list only completes the other one: the games are shown without it if it fails.
  Future<ChessComGameList?> _tryGetPgnGames(
    ChessComRepository repository,
    ChessComMonth month,
  ) async {
    try {
      return await repository.getPgnGames(username, month);
    } on Exception catch (e) {
      _logger.warning('Could not get the PGN of ${month.key}: $e');
      return null;
    }
  }
}

@freezed
sealed class const ChessComGamesState._() with _$ChessComGamesState {
  const factory({
    @Default(IListConst<ChessComGame>([])) IList<ChessComGame> games,

    /// The months whose games are not loaded yet.
    @Default(IListConst<ChessComMonth>([])) IList<ChessComMonth> remainingMonths,
    @Default(false) bool isLoadingMore,

    /// Why older games could not be loaded.
    Object? loadMoreError,

    /// Whether chess.com could not be reached, so that the last games may be missing.
    @Default(false) bool isOffline,

    /// When chess.com made the list of the last games, which may miss the ones played since then.
    DateTime? updatedAt,

    /// When the player finished their last game, by their statistics, which chess.com updates
    /// right away.
    DateTime? lastGameAt,
  }) = _ChessComGamesState;

  bool get hasMore => remainingMonths.isNotEmpty;

  /// Whether the player finished a game that the lists of chess.com do not have yet.
  bool get missesLastGames {
    final lastGameAt = this.lastGameAt;
    if (lastGameAt == null || isOffline) return false;
    // The two dates of a game can be some seconds apart.
    final limit = lastGameAt.subtract(const Duration(minutes: 2));
    return games.every((game) => game.endTime.isBefore(limit));
  }
}
