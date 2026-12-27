import 'package:lichess_mobile/src/binding/binding_fdroid.dart';
import 'package:lichess_mobile/src/bootstrap.dart';
import 'package:lichess_mobile/src/chessdotstock_app.dart';

Future<void> main() {
  return bootstrapApp(
    // The flavor of Lichess Mobile without Firebase.
    FdroidLichessBinding.ensureInitialized,
    app: const ChessdotstockInitializationScreen(),
    onFirstRun: initializeEnginePreferences,
    useNotifications: false,
  );
}
