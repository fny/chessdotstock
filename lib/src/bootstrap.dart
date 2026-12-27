import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/init.dart';
import 'package:lichess_mobile/src/intl.dart';
import 'package:lichess_mobile/src/service/app_log_service.dart';
import 'package:lichess_mobile/src/service/sound_service.dart';
import 'package:lichess_mobile/src/utils/riverpod.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' show LiquidGlassWidgets;
import 'package:material_ui/material_ui.dart';

Future<void> bootstrapApp(
  AppLichessBinding Function() initializeBinding, {
  required Widget app,

  /// Called on the first launch, before the app reads the preferences.
  Future<void> Function()? onFirstRun,
}) async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  final lichessBinding = initializeBinding();

  // Show splash screen until app is ready
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await Future.wait([
    lichessBinding.preloadSharedPreferences(),
    // Liquid glass is only used on iOS: pre-warm its shaders there.
    if (defaultTargetPlatform == TargetPlatform.iOS) LiquidGlassWidgets.initialize(),
  ]);

  // Must complete before the app reads the preferences.
  final isFirstRun = await initializePreferences();
  if (isFirstRun) await onFirstRun?.call();

  setupIntl(widgetsBinding);

  // Background initialization tasks (non-blocking for first frame)
  unawaited(preloadPieceImages());
  unawaited(initializeApp());
  unawaited(SoundService.initialize());

  runApp(
    LiquidGlassWidgets.wrap(
      theme: const .ios27(),
      brightnessResolver: Theme.maybeBrightnessOf,
      child: ProviderScope(observers: [ProviderLogger()], retry: lichessProviderRetry, child: app),
    ),
  );
}
