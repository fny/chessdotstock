import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:material_ui/material_ui.dart';

class const FeedbackTile({
  final Widget? leading,
  required final Widget title,
  final Widget? subtitle,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final defaultFontSize = DefaultTextStyle.of(context).style.fontSize;

    return Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 16.0)],
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              DefaultTextStyle.merge(
                style: TextStyle(
                  fontSize: defaultFontSize != null ? defaultFontSize * 1.2 : null,
                  fontWeight: FontWeight.bold,
                ),
                child: title,
              ),
              ?subtitle,
            ],
          ),
        ),
      ],
    );
  }
}

class const SideToPlayPiece({required final Side side}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pieceSet = ref.watch(boardPreferencesProvider.select((value) => value.pieceSet));
    final boardPrefs = ref.watch(boardPreferencesProvider);

    final brightness = Theme.of(context).brightness;
    final piece = side == Side.white ? PieceKind.whiteKing : PieceKind.blackKing;
    final asset = pieceSet.assets[piece]!;

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        ColorAdjustFilter(
          brightness: boardPrefs.effectiveBrightness(brightness),
          hue: boardPrefs.hue,
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4.0),
              color: brightness == Brightness.light
                  ? boardPrefs.boardTheme.colors.lightSquare
                  : boardPrefs.boardTheme.colors.darkSquare,
            ),
          ),
        ),
        Image.asset(
          asset.assetName,
          width: 48,
          height: 48,
          bundle: asset.bundle,
          package: asset.package,
        ),
      ],
    );
  }
}
