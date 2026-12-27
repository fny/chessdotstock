import 'package:lichess_mobile/src/widgets/background.dart';
import 'package:material_ui/material_ui.dart';

/// The navigator of the app, for the code that has no [BuildContext].
final appNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'app');

/// A [MaterialPageRoute] that always builds the same screen widget.
///
/// This route wraps the [screen] with a [FullScreenBackground] to ensure that the background
/// is always filled with the configured app's background color.
class MaterialScreenRoute<T extends Object?>({
  /// The widget that this page route always builds.
  required final Widget screen,
  super.settings,
  super.maintainState,
  super.fullscreenDialog,
  super.allowSnapshotting,
}) extends MaterialPageRoute<T> {
  this : super(builder: (_) => FullScreenBackground(child: screen));
}

/// Builds a new route for the [screen].
///
/// This route wraps the [screen] with a [FullScreenBackground] to ensure that the background
/// is always filled with the configured app's background color.
Route<T> buildScreenRoute<T>({
  required Widget screen,
  bool fullscreenDialog = false,
  RouteSettings? settings,
}) {
  return MaterialScreenRoute<T>(
    screen: screen,
    fullscreenDialog: fullscreenDialog,
    settings: settings,
  );
}
