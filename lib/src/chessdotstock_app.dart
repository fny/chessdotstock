import 'dart:convert';
import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoUiCompatibilityBridge;
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:l10n_esperanto/l10n_esperanto.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/intl.dart';
import 'package:lichess_mobile/src/model/common/preloaded_data.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/service/app_log_service.dart';
import 'package:lichess_mobile/src/service/background_analysis_service.dart';
import 'package:lichess_mobile/src/service/local_analysis_service.dart';
import 'package:lichess_mobile/src/theme.dart';
import 'package:lichess_mobile/src/ui_event_coordinator.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/chesscom/home_screen.dart';
import 'package:lichess_mobile/src/widgets/platform.dart' show usePinnedNavBar;
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' show GlassNavigationShell;
import 'package:material_ui/material_ui.dart';

/// Chooses the full Stockfish, which ships with the app, and more than one core for the first run.
///
/// The defaults of Lichess are for an app that has to download the network first.
Future<void> initializeEnginePreferences() => LichessBinding.instance.sharedPreferences.setString(
  PrefCategory.engineEvaluation.storageKey,
  jsonEncode(
    EngineEvaluationPrefState.defaults
        .copyWith(
          enginePref: ChessEnginePref.sfLatest,
          numEngineCores: math.max(1, (maxEngineCores / 2).ceil()),
        )
        .toJson(),
  ),
);

/// The entry point of chess[dot]stock: loads what the app needs, then shows it.
class const ChessdotstockInitializationScreen({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<PreloadedData>>(preloadedDataProvider, (_, state) {
      if (state.hasValue || state.hasError) FlutterNativeSplash.remove();
    });

    switch (ref.watch(preloadedDataProvider)) {
      case AsyncData():
        return const ChessdotstockApp();
      case AsyncError(:final error, :final stackTrace):
        debugPrint('SEVERE: [App] could not initialize app; $error\n$stackTrace');
        return const SizedBox.shrink();
      case _:
        return const SizedBox.shrink();
    }
  }
}

/// The root widget: the theme and the localizations of Lichess Mobile around our own screens.
class const ChessdotstockApp({super.key}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<ChessdotstockApp> createState() => _ChessdotstockAppState();
}

class _ChessdotstockAppState() extends ConsumerState<ChessdotstockApp> {
  @override
  void initState() {
    super.initState();
    // First, as it must be listening before anything has a chance to emit.
    ref.read(uiEventCoordinatorProvider).start();
    ref.read(appLogServiceProvider).start();
    ref.read(localAnalysisServiceProvider.notifier).start();
    ref.read(backgroundAnalysisServiceProvider).start();
  }

  @override
  Widget build(BuildContext context) {
    final (themeMode, backgroundColor, locale) = ref.watch(
      generalPreferencesProvider.select(
        (prefs) => (prefs.themeMode, prefs.backgroundColor, prefs.locale),
      ),
    );
    final boardTheme = ref.watch(boardPreferencesProvider.select((prefs) => prefs.boardTheme));

    return MaterialApp(
      navigatorKey: appNavigatorKey,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
        MaterialLocalizationsEo.delegate,
        CupertinoLocalizationsEo.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      title: 'chess[dot]stock',
      debugShowCheckedModeBanner: false,
      theme: makeAppTheme(
        context,
        themeMode: themeMode,
        backgroundColor: backgroundColor,
        boardTheme: boardTheme,
      ),
      // The packages still build some of their widgets from Flutter's own Material and Cupertino.
      builder: (context, child) {
        // Here because it runs again, before the screens, when the language changes.
        Intl.defaultLocale = intlLocaleFor(
          Localizations.localeOf(context),
          View.of(context).platformDispatcher.locales,
        );
        final iconTheme = IconTheme.of(context);
        // ignore: deprecated_member_use
        return MaterialUiCompatibilityBridge(
          // ignore: deprecated_member_use
          child: CupertinoUiCompatibilityBridge(
            child: GlassNavigationShell(
              enabled: usePinnedNavBar(context),
              child: IconTheme(data: iconTheme, child: child!),
            ),
          ),
        );
      },
      home: const ChessComHomeScreen(),
    );
  }
}
