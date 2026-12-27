import 'dart:convert';

import 'package:deep_pick/deep_pick.dart';
import 'package:lichess_mobile/src/model/common/uci.dart';

/// A JSON decoder that decodes UTF-8 bytes.
///
/// This is a fusion of [Utf8Decoder] and [JsonDecoder] which is more efficient
/// than decoding the bytes to a string and then parsing the JSON.
final jsonUtf8Decoder = const Utf8Decoder().fuse(const JsonDecoder());

extension UciExtension on Pick {
  /// Matches a UciPath from a string.
  UciPath asUciPathOrThrow() {
    final value = required().asStringOrThrow();
    return UciPath(value);
  }
}

extension TimeExtension on Pick {
  /// Matches a DateTime from milliseconds since unix epoch.
  DateTime asDateTimeFromMillisecondsOrThrow() {
    final value = required().value;
    if (value is DateTime) {
      return value;
    }
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    throw PickException.fromPick(this, "can't be casted to DateTime");
  }

  /// Matches a Duration from seconds
  Duration asDurationFromSecondsOrThrow() {
    final value = required().value;
    if (value is Duration) {
      return value;
    }
    if (value is int) {
      return Duration(seconds: value);
    } else if (value is double) {
      return Duration(milliseconds: (value * 1000).toInt());
    }
    throw PickException.fromPick(this, "can't be casted to Duration");
  }
}
