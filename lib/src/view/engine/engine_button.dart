import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:material_ui/material_ui.dart';

/// A button to turn the live engine on and off, with the depth it reached on the current position.
///
/// The chip is in the accent color when the engine is on, and filled while it is computing.
class const EngineButton({
  required final EngineEvaluationFilters filters,
  final VoidCallback? onTap,
  final ClientEval? savedEval,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(engineEvaluationPreferencesProvider);
    final (:engine, :engineSpec, eval: localEval, :isComputing, currentWork: _) = ref.watch(
      engineEvaluationProvider(filters),
    );
    final eval = pickBestClientEval(localEval: localEval, savedEval: savedEval);

    final colorScheme = ColorScheme.of(context);
    final textColor = prefs.isEnabled
        ? colorScheme.primary
        : IconTheme.of(context).color ?? TextTheme.of(context).bodyMedium!.color!;
    final isFilled = prefs.isEnabled && isComputing;
    final chipContentColor = isFilled ? colorScheme.onPrimary : textColor;

    final loadingIndicator = SpinKitFadingFour(color: chipContentColor, size: 10);

    const microChipSize = 28.0;
    final iconTextStyle = TextStyle(
      color: chipContentColor,
      fontFeatures: const [FontFeature.tabularFigures()],
      fontWeight: FontWeight.w600,
      fontSize: 11,
    );

    final badge = prefs.isEnabled && eval is CloudEval ? 'CLOUD' : null;

    final chip = Badge(
      offset: const Offset(4, -7),
      backgroundColor: ColorScheme.of(context).tertiaryContainer,
      textColor: ColorScheme.of(context).onTertiaryContainer,
      label: badge != null ? Text(badge) : null,
      textStyle: const TextStyle(fontSize: 8),
      isLabelVisible: badge != null,
      child: Stack(
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder<Color?>(
            curve: Curves.easeInOut,
            tween: ColorTween(end: textColor),
            duration: const Duration(milliseconds: 300),
            builder: (BuildContext context, Color? color, Widget? _) {
              return TweenAnimationBuilder<double>(
                curve: Curves.easeInOut,
                tween: Tween(end: isFilled ? 1.0 : 0.0),
                duration: const Duration(milliseconds: 300),
                builder: (BuildContext context, double fill, Widget? _) {
                  return CustomPaint(
                    size: const Size(microChipSize, microChipSize),
                    painter: MicroChipPainter(color ?? textColor, fill: fill),
                  );
                },
              );
            },
          ),
          SizedBox(
            width: microChipSize,
            height: microChipSize,
            child: RepaintBoundary(
              child: Center(
                child: !prefs.isEnabled
                    ? const SizedBox.shrink()
                    : eval is CloudEval
                    ? Text('${math.min(99, eval.depth)}', style: iconTextStyle)
                    : switch (engine) {
                        // No engine has been asked for yet.
                        null => Text('-', style: iconTextStyle),
                        AsyncError() => Text('!', style: iconTextStyle),
                        AsyncValue(isLoading: true) => loadingIndicator,
                        _ =>
                          eval?.depth != null
                              ? Text('${math.min(99, eval!.depth)}', style: iconTextStyle)
                              : loadingIndicator,
                      },
              ),
            ),
          ),
        ],
      ),
    );

    final semanticsLabel =
        '${context.l10n.appLiveEngine}: '
        '${prefs.isEnabled ? context.l10n.appEngineLive : context.l10n.appEngineOffline}';

    return BottomBar.isGlass(context)
        ? BottomBarGlassButton(
            semanticsLabel: semanticsLabel,
            onTap: onTap,
            // A circle, like a button with an icon alone.
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: chip,
          )
        : SemanticIconButton(semanticsLabel: semanticsLabel, onPressed: onTap, icon: chip);
  }
}

/// Paints a micro chip, whose core is filled with [color] in proportion to [fill], from 0 (outlined)
/// to 1 (filled).
class const MicroChipPainter(final Color color, {final double fill = 0.0}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pinLength = 3.5;
    const pinRadius = Radius.circular(1);
    const innerRimWidth = 1.0;
    const outerRimWidth = 1.5;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final outerStrokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = outerRimWidth;

    final innerStrokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = innerRimWidth;

    final innerSquareSize = size.width - pinLength - innerRimWidth - outerRimWidth;

    final innerSquarePath = Path()
      ..addRRect(
        RRect.fromLTRBR(
          pinLength + innerRimWidth + outerRimWidth,
          pinLength + innerRimWidth + outerRimWidth,
          innerSquareSize,
          innerSquareSize,
          const Radius.circular(2),
        ),
      );

    final outerRimPath = Path()
      ..addRRect(
        RRect.fromLTRBR(
          pinLength,
          pinLength,
          size.width - pinLength,
          size.height - pinLength,
          const Radius.circular(4),
        ),
      );

    final pinsPath = Path();
    final chipSide = size.width - pinLength * 2;
    final pinsMargin = (chipSide - chipSide * 0.6) / 2;
    final pinWidth = chipSide / 10;
    final pinSpacing = (chipSide - (pinsMargin * 2) - 3 * pinWidth) / 2;
    // draw left pins
    for (var i = 0; i < 3; i++) {
      pinsPath.addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(
            0,
            pinLength + pinsMargin + i * (pinWidth + pinSpacing),
            pinLength,
            pinWidth,
          ),
          topLeft: pinRadius,
          bottomLeft: pinRadius,
        ),
      );
    }
    // draw right pins
    for (var i = 0; i < 3; i++) {
      pinsPath.addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(
            size.width - pinLength,
            pinLength + pinsMargin + i * (pinWidth + pinSpacing),
            pinLength,
            pinWidth,
          ),
          topRight: pinRadius,
          bottomRight: pinRadius,
        ),
      );
    }
    // draw top pins
    for (var i = 0; i < 3; i++) {
      pinsPath.addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(
            pinLength + pinsMargin + i * (pinWidth + pinSpacing),
            0,
            pinWidth,
            pinLength,
          ),
          topLeft: pinRadius,
          topRight: pinRadius,
        ),
      );
    }
    // draw bottom pins
    for (var i = 0; i < 3; i++) {
      pinsPath.addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(
            pinLength + pinsMargin + i * (pinWidth + pinSpacing),
            size.height - pinLength,
            pinWidth,
            pinLength,
          ),
          bottomLeft: pinRadius,
          bottomRight: pinRadius,
        ),
      );
    }

    canvas.drawPath(outerRimPath, outerStrokePaint);
    canvas.drawPath(pinsPath, fillPaint);
    if (fill > 0) {
      canvas.drawPath(
        innerSquarePath,
        Paint()
          ..color = color.withValues(alpha: color.a * fill)
          ..style = PaintingStyle.fill,
      );
    }
    canvas.drawPath(innerSquarePath, innerStrokePaint);
  }

  @override
  bool shouldRepaint(covariant MicroChipPainter oldDelegate) =>
      color != oldDelegate.color || fill != oldDelegate.fill;
}
