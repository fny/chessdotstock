extension DurationExtensions on Duration {
  /// Returns a string representation of this duration, like H:MM:SS.m
  ///
  /// If [showTenths] is `true` and the duration is less than one hour, the
  /// representation is H:MM:SS.m, otherwise it is H:MM:SS.
  String toHoursMinutesSeconds({bool showTenths = false}) {
    if (inHours == 0) {
      return '${inMinutes.remainder(60).toString().padLeft(2, '0')}:${inSeconds.remainder(60).toString().padLeft(2, '0')}${showTenths ? '.${inMilliseconds.remainder(1000) ~/ 100}' : ''}';
    } else {
      return '$inHours:${inMinutes.remainder(60).toString().padLeft(2, '0')}:${inSeconds.remainder(60).toString().padLeft(2, '0')}';
    }
  }
}
