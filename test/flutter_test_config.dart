import 'dart:async';

import 'package:lichess_mobile/src/constants.dart';

/// Runs before the tests of every file.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // Off in the app as a test, but its code is still there, and so are its tests.
  lichessCloudEnabled = true;
  await testMain();
}
