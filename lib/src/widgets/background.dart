import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:material_ui/material_ui.dart';

/// Applies the configured theme to the child widget.
///
/// Since the background is always full screen, this widget should be used to wrap only [Scaffold] widgets.
class const FullScreenBackground({
  /// The child widget to apply the theme to.
  required final Widget child,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backgroundColor = ref.watch(
      generalPreferencesProvider.select((prefs) => prefs.backgroundColor),
    );
    if (backgroundColor == null) return child;
    return Stack(
      children: [
        ColoredBox(color: backgroundColor.$1.darker, child: const SizedBox.expand()),
        Positioned.fill(child: child),
      ],
    );
  }
}
