import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/glass_toast_host.dart';
import 'package:material_ui/material_ui.dart';

/// A centered circular progress indicator
class const CenterLoadingIndicator({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator.adaptive());
  }
}

/// A screen with an error message and a retry button.
///
/// This widget is intended to be used when a request fails and the user can
/// retry it.
class const FullScreenRetryRequest({super.key, required final VoidCallback onRetry})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(context.l10n.mobileSomethingWentWrong, style: Styles.sectionTitle),
          const SizedBox(height: 10),
          FilledButton.tonal(onPressed: onRetry, child: Text(context.l10n.retry)),
        ],
      ),
    );
  }
}

enum SnackBarType() {
  error,
  info,
  success,
}

/// Shows a snackbar with the given message: a Material [SnackBar] on Android, a liquid glass toast
/// at the top of the screen on iOS.
void showSnackBar(
  BuildContext context,
  String message, {
  SnackBarType type = SnackBarType.info,
  Duration? duration,
}) {
  SnackBarPresenter.of(context).show(message, type: type, duration: duration);
}

/// Shows snackbars like [showSnackBar], without a [BuildContext].
///
/// Get it before an async gap that may unmount the context (e.g. a closing bottom sheet).
sealed class SnackBarPresenter {
  factory of(BuildContext context) {
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      // The root overlay, above the app bars and the tab bar, and kept when the route is popped.
      // The context of the root navigator itself (as given by services) is above that overlay.
      return _GlassToastPresenter(
        Overlay.maybeOf(context, rootOverlay: true) ?? Navigator.of(context).overlay!,
      );
    }
    return _MaterialSnackBarPresenter(ScaffoldMessenger.of(context), ColorScheme.of(context));
  }

  /// Whether the presenter can still show a snackbar.
  bool get mounted;

  /// Shows a snackbar with the given message.
  void show(String message, {SnackBarType type = SnackBarType.info, Duration? duration});
}

class _MaterialSnackBarPresenter(
  final ScaffoldMessengerState _messenger,
  final ColorScheme _colorScheme,
) implements SnackBarPresenter {
  @override
  bool get mounted => _messenger.mounted;

  @override
  void show(String message, {SnackBarType type = SnackBarType.info, Duration? duration}) {
    _messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: type == SnackBarType.error ? TextStyle(color: _colorScheme.onError) : null,
        ),
        backgroundColor: type == SnackBarType.error ? _colorScheme.error : null,
        duration: duration ?? const Duration(milliseconds: 4000),
      ),
    );
  }
}

class _GlassToastPresenter(final OverlayState _overlay) implements SnackBarPresenter {
  @override
  bool get mounted => _overlay.mounted;

  @override
  void show(String message, {SnackBarType type = SnackBarType.info, Duration? duration}) {
    showGlassToast(_overlay, message, type: type, duration: duration ?? const Duration(seconds: 4));
  }
}
