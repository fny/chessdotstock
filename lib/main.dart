import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/bootstrap.dart';
import 'package:lichess_mobile/src/chessdotstock_app.dart';

Future<void> main() {
  return bootstrapApp(
    AppLichessBinding.ensureInitialized,
    app: const ChessdotstockInitializationScreen(),
    onFirstRun: initializeEnginePreferences,
  );
}
