import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/styles/icon_extensions.dart';
import 'package:lichess_mobile/src/widgets/misc.dart';
import 'package:material_ui/material_ui.dart';

/// A widget that displays a [AppBarTitleText] preceded by an icon based on the variant type.
class const VariantAppBarTitle({
  super.key,
  required final Variant variant,
  required final String title,
}) extends StatelessWidget {
  static const excludedIcons = [Variant.standard, Variant.fromPosition];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!excludedIcons.contains(variant)) ...[Icon(variant.icon), const SizedBox(width: 5.0)],
        Flexible(child: AppBarTitleText(title)),
      ],
    );
  }
}
