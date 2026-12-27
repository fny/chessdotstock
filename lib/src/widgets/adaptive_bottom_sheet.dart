import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoColors;
import 'package:lichess_mobile/src/widgets/glass_modal.dart';
import 'package:material_ui/material_ui.dart';

/// The minimum height of an iOS bottom sheet that doesn't expand ([showAdaptiveBottomSheet]), as a
/// fraction of the screen height.
///
/// The same for every sheet, so that short sheets (menus, filters, settings) open at the same
/// height whatever their content.
const kBottomSheetMinHeightFraction = 0.45;

/// Shows a modal bottom sheet: a Material bottom sheet on Android, an inset card on iOS.
///
/// The iOS sheet is still a Material modal bottom sheet (drag to dismiss, keyboard, constraints
/// work as usual), with a transparent background and the content in a card that floats inset from
/// the screen edges, like an iOS 26 sheet at a partial height.
///
/// The card is opaque and flat ([OpaqueBottomSheetFrame]), with opaque content.
///
/// The iOS sheet doesn't expand: it has no drag handle ([showDragHandle] is Android only), its
/// minimum height is [kBottomSheetMinHeightFraction] of the screen height, replacing the minimum
/// height of [constraints], and it stays below the status bar.
///
/// For sheets that expand, use [showAdaptiveDraggableBottomSheet].
Future<T?> showAdaptiveBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isDismissible = true,
  bool isScrollControlled = false,
  bool useRootNavigator = false,
  bool showDragHandle = false,
  bool useSafeArea = false,
  BoxConstraints? constraints,
}) {
  final isIOS = Theme.of(context).platform == TargetPlatform.iOS;
  return showModalBottomSheet<T>(
    context: context,
    isDismissible: isDismissible,
    isScrollControlled: isScrollControlled,
    useRootNavigator: useRootNavigator,
    // A floating card must not grow under the status bar.
    useSafeArea: isIOS || useSafeArea,
    constraints: isIOS ? _iosSheetConstraints(context, constraints) : constraints,
    showDragHandle: !isIOS && showDragHandle,
    backgroundColor: isIOS ? Colors.transparent : null,
    elevation: isIOS ? 0 : null,
    builder: isIOS
        ? (context) => OpaqueBottomSheetFrame(layout: .fixed, child: builder(context))
        : builder,
  );
}

BoxConstraints _iosSheetConstraints(BuildContext context, BoxConstraints? constraints) {
  // Without constraints, the Material sheet falls back to the theme's, then to a 640 max width.
  final base =
      constraints ??
      Theme.of(context).bottomSheetTheme.constraints ??
      const BoxConstraints(maxWidth: 640);
  final minHeight = MediaQuery.heightOf(context) * kBottomSheetMinHeightFraction;
  return base.copyWith(
    minHeight: minHeight,
    maxHeight: base.maxHeight < minHeight ? minHeight : null,
  );
}

/// Inset of the iOS sheet cards from the screen edges.
const _kSheetMargin = 8.0;

/// Corner radius of the iOS sheets on a screen with square corners (a home button).
const _kSquareScreenSheetRadius = 12.0;

/// The corner radius of an iOS sheet [inset] from the screen edges: concentric with the screen
/// corners, like the iOS 26 sheets, so that every sheet has the same corners on a given device.
///
/// The inset cards are [_kSheetMargin] from the edges; an edge to edge sheet (full height) has the
/// radius of the screen corners. On a screen with square corners, a fixed radius.
double _sheetCornerRadius(BuildContext context, {double inset = _kSheetMargin}) {
  final screenRadius = _screenCornerRadius(context);
  return screenRadius == 0 ? _kSquareScreenSheetRadius : screenRadius - inset;
}

/// The corner radius of the iOS screen, which Flutter can't read: guessed from the screen size,
/// like the liquid glass package does for its own sheets
/// (`GlassThemeHelpers.resolveAdaptiveRadius`, not exported).
///
/// Read from the view, not the media query, whose padding a sheet may have removed.
double _screenCornerRadius(BuildContext context) {
  final view = View.of(context);
  // A screen with a home button has no bottom safe area, and square corners.
  if (view.viewPadding.bottom == 0) return 0;
  final size = view.physicalSize / view.devicePixelRatio;
  // Pro Max and Plus iPhones (932 or 926 points), then the other Face ID iPhones.
  return size.longestSide >= 900 ? 54.0 : 46.0;
}

/// How an [OpaqueBottomSheetFrame] lays out its sheet.
enum OpaqueSheetLayout() {
  /// A sheet that doesn't expand ([showAdaptiveBottomSheet]): inset from the screen edges, without
  /// a drag handle, short content at the top.
  fixed,

  /// A sheet that expands ([showAdaptiveDraggableBottomSheet]): inset from the screen edges, with a
  /// drag handle, the content filling the card.
  draggable,
}

/// The iOS frame of a bottom sheet: an opaque, flat card, with corners concentric with the screen
/// corners, like the iOS 26 sheets.
class const OpaqueBottomSheetFrame({
  required final Widget child,
  required final OpaqueSheetLayout layout,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(_kSheetMargin),
      child: Material(
        color: opaqueModalColor(context),
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(_sheetCornerRadius(context, inset: _kSheetMargin)),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        // An inset card ends just above the home indicator: the content needs no bottom safe area.
        child: MediaQuery.removePadding(
          context: context,
          removeBottom: true,
          child: switch (layout) {
            // At the sheet's minimum height, short content stays at the top.
            .fixed => Align(alignment: Alignment.topCenter, heightFactor: 1.0, child: child),
            .draggable => Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: Container(
                    width: 36,
                    height: 5,
                    decoration: BoxDecoration(
                      color: CupertinoColors.tertiaryLabel.resolveFrom(context),
                      borderRadius: const BorderRadius.all(Radius.circular(2.5)),
                    ),
                  ),
                ),
                Expanded(child: child),
              ],
            ),
          },
        ),
      ),
    );
  }
}

/// A modal bottom sheet container that adapts to the content size.
///
/// This is typically used with [showModalBottomSheet] to display a
/// context menu.
///
/// This is meant for content that mostly fits on the screen, not for long lists.
class const BottomSheetScrollableContainer({
  required final List<Widget> children,
  final EdgeInsetsGeometry? padding = const EdgeInsets.symmetric(vertical: 16.0),
  final ScrollController? scrollController,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // The safe area is in the scroll view's padding, so that the content scrolls under it.
    return SingleChildScrollView(
      controller: scrollController,
      padding: (padding ?? EdgeInsets.zero).add(MediaQuery.paddingOf(context)),
      child: ListBody(children: children),
    );
  }
}

class const BottomSheetContextMenuAction({
  required final Widget child,
  final IconData? icon,
  final VoidCallback? onPressed,
  final bool closeOnPressed = true,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: child,
      onTap: () {
        if (closeOnPressed) {
          Navigator.of(context).pop();
        }
        onPressed?.call();
      },
    );
  }
}
