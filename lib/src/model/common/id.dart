import 'package:deep_pick/deep_pick.dart';

extension type const StringId(String value);

extension type const GameId._(String value) implements StringId {
  const new(this.value) : assert(value.length == 8);

  /// The id of a game that is not on lichess.org, such as one played on chess.com.
  ///
  /// Lichess game ids only have letters and digits, so the prefix makes a clash impossible.
  const new local(String hash) : value = '$localPrefix$hash', assert(hash.length == 7);

  new fromJson(dynamic json) : this(json as String);

  static const localPrefix = '_';

  /// Whether the game only exists on this device. Its id must never be sent to a server.
  bool get isLocal => value.startsWith(localPrefix);
}

extension IDPick on Pick {
  GameId asGameIdOrThrow() {
    final value = required().value;
    if (value is String) {
      return GameId(value);
    }
    throw PickException.fromPick(this, "can't be casted to GameId");
  }
}
