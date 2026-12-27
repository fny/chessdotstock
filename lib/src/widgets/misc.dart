import 'package:auto_size_text/auto_size_text.dart';
import 'package:material_ui/material_ui.dart';

/// A widget that displays a title in the app bar with auto-sizing text.
class const AppBarTitleText(
  final String text, {
  super.key,
  final double? minFontSize,
  final double? maxFontSize,
  final int maxLines = 1,
}) extends StatelessWidget {
  this : assert(maxLines > 0 && maxLines <= 2);

  @override
  Widget build(BuildContext context) {
    return AutoSizeText(
      text,
      maxLines: maxLines,
      style: maxLines > 1 ? const TextStyle(height: 1) : null,
      minFontSize: minFontSize ?? 15.0,
      maxFontSize:
          maxFontSize ??
          (maxLines > 1 ? 18 : AppBarTheme.of(context).titleTextStyle?.fontSize ?? 20.0),
      overflow: TextOverflow.ellipsis,
    );
  }
}
