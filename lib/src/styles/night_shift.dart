import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/theme.dart';
import 'package:material_ui/material_ui.dart';

/// The colors of the "Night Shift" design: a near-black or pale ground, and the two greens of the
/// app icon.
enum NightShift({
  required final Color background,
  required final Color card,
  required final Color ink,
  required final Color dim,
  required final Color line,

  /// The green of buttons and other filled shapes.
  required final Color accent,

  /// The green of text and thin lines, which must be readable on [background].
  required final Color accentText,

  /// The color of what is on [accent].
  required final Color onAccent,

  /// The colors of a game that the player won and of one that they lost.
  required final Color win,
  required final Color loss,
}) {
  dark(
    background: Color(0xFF0D100C),
    card: Color(0xFF171C15),
    ink: Color(0xFFF2F5EE),
    dim: Color(0xFF9AA391),
    line: Color(0xFF2C3527),
    accent: Color(0xFFB2E068),
    accentText: Color(0xFFB2E068),
    onAccent: Color(0xFF10160B),
    win: Color(0xFF81B64C),
    loss: Color(0xFFE5484D),
  ),
  light(
    background: Color(0xFFF3F5EE),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF141A10),
    dim: Color(0xFF586152),
    line: Color(0xFFD9DFD0),
    accent: Color(0xFFA6D667),
    accentText: Color(0xFF5F9A30),
    onAccent: Color(0xFF10160B),
    win: Color(0xFF81B64C),
    loss: Color(0xFFD13438),
  );

  /// The color of what shows the share of White: the score bar beside the board and the charts of
  /// a game. The same in the light and in the dark theme, and with every board.
  static const whiteSide = Color(0xFFC9E79B);

  /// The color of what shows the share of Black. See [whiteSide].
  static const blackSide = Color(0xFF5C8A2C);

  static NightShift of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;

  /// The theme of a screen in this design: the theme of the app, with these colors.
  static ThemeData themeOf(BuildContext context) {
    final colors = of(context);
    final base = Theme.of(context);
    const radius = BorderRadius.all(Radius.circular(14.0));
    const shape = RoundedRectangleBorder(borderRadius: radius);
    final error = base.colorScheme.error;
    OutlineInputBorder border(Color color, [double width = 1.5]) => OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: color, width: width),
    );

    return base.copyWith(
      scaffoldBackgroundColor: colors.background,
      colorScheme: base.colorScheme.copyWith(
        surface: colors.background,
        surfaceContainerLowest: colors.background,
        surfaceContainerLow: colors.card,
        surfaceContainer: colors.card,
        surfaceContainerHigh: colors.card,
        surfaceContainerHighest: colors.card,
        onSurface: colors.ink,
        onSurfaceVariant: colors.dim,
        primary: colors.accentText,
        onPrimary: colors.background,
        secondaryContainer: colors.accent,
        onSecondaryContainer: colors.onAccent,
        outline: colors.line,
        outlineVariant: colors.line,
      ),
      extensions: [
        for (final extension in base.extensions.values)
          switch (extension) {
            CustomTheme() => extension.copyWith(plainListBackground: colors.background),
            LichessCustomColors() => extension.copyWith(green: colors.win, red: colors.loss),
            _ => extension,
          },
      ],
      // The sliders and switches of iOS take their color from here. Not [accent]: their white
      // thumb must stand out on it.
      cupertinoOverrideTheme: base.cupertinoOverrideTheme?.copyWith(primaryColor: colors.win),
      dividerTheme: DividerThemeData(color: colors.line),
      cardTheme: base.cardTheme.copyWith(color: colors.card),
      listTileTheme: ListTileThemeData(
        textColor: colors.ink,
        iconColor: colors.dim,
        titleTextStyle: TextStyle(fontSize: 17, fontWeight: .w600, color: colors.ink),
        subtitleTextStyle: TextStyle(fontSize: 14, color: colors.dim),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.card,
        selectedColor: colors.accent,
        showCheckmark: false,
        shape: const StadiumBorder(),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected) ? colors.accent : colors.line,
          ),
        ),
        labelStyle: TextStyle(fontSize: 15, fontWeight: .w600, color: colors.ink),
        secondaryLabelStyle: TextStyle(fontSize: 15, fontWeight: .w700, color: colors.onAccent),
        padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 8.0),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.accent,
          foregroundColor: colors.onAccent,
          disabledBackgroundColor: colors.accent.withValues(alpha: 0.5),
          minimumSize: const Size(64.0, 52.0),
          shape: shape,
          textStyle: const TextStyle(fontSize: 17, fontWeight: .w700),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colors.card,
        hintStyle: TextStyle(color: colors.dim),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 17.0),
        // As heavy as the button below it.
        enabledBorder: border(colors.dim.withValues(alpha: 0.6)),
        disabledBorder: border(colors.line),
        focusedBorder: border(colors.accentText, 2.0),
        errorBorder: border(error),
        focusedErrorBorder: border(error, 2.0),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: colors.accentText),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: colors.accentText),
    );
  }
}
