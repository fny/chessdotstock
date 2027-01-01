import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';

part 'chesscom_preferences.freezed.dart';
part 'chesscom_preferences.g.dart';

/// A provider for the chess.com player whose games are shown.
final chessComPreferencesProvider = NotifierProvider<ChessComPreferences, ChessComPrefs>(
  ChessComPreferences.new,
  name: 'ChessComPreferencesProvider',
);

/// The most players that are remembered.
const _kMaxRecentUsernames = 8;

class ChessComPreferences() extends Notifier<ChessComPrefs> with PreferencesStorage<ChessComPrefs> {
  @override
  final prefCategory = PrefCategory.chessCom;

  @override
  ChessComPrefs get defaults => const ChessComPrefs();

  @override
  ChessComPrefs fromJson(Map<String, dynamic> json) => ChessComPrefs.fromJson(json);

  @override
  ChessComPrefs build() => fetch();

  /// Shows the games of [username].
  Future<void> setUsername(String username) => save(
    state.copyWith(
      username: username,
      recentUsernames: [
        username,
        ...state.recentUsernames.where((name) => name.toLowerCase() != username.toLowerCase()),
      ].take(_kMaxRecentUsernames).toList(),
    ),
  );

  /// Removes a player from the ones that are remembered.
  Future<void> forget(String username) => save(
    state.copyWith(
      recentUsernames: state.recentUsernames.where((name) => name != username).toList(),
    ),
  );

  /// Removes all the players that are remembered, except the one whose games are shown.
  Future<void> forgetOthers() => save(state.copyWith(recentUsernames: [?state.player]));
}

@Freezed(fromJson: true, toJson: true)
sealed class const ChessComPrefs._() with _$ChessComPrefs implements Serializable {
  const factory({String? username, @Default(<String>[]) List<String> recentUsernames}) =
      _ChessComPrefs;

  factory fromJson(Map<String, dynamic> json) => _$ChessComPrefsFromJson(json);

  /// The player whose games are shown, null for a new user.
  ///
  /// The previous versions of the app could have remembered players without a current one.
  String? get player => username ?? recentUsernames.firstOrNull;
}
