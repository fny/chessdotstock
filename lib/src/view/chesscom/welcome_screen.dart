import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_preferences.dart';
import 'package:lichess_mobile/src/styles/night_shift.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/chesscom/username_form.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';

/// The name of the engine, which is written in the accent color in the title.
const _kEngineName = 'Stockfish';

/// The two colors of the chessboard at the top of the picture.
const _kBoardDark = Color(0xFF26221F);
const _kBoardLight = Color(0xFF312C28);

/// Well-known players of chess.com, for a visitor who has no account there.
const _kExamples = ['magnuscarlsen', 'hikaru', 'gothamchess'];

/// The first screen of a new user, which asks whose chess.com games to load.
class const WelcomeScreen({
  /// Whether the screen is shown to a user who already has a player, from the settings: it can be
  /// left, and a new player closes it and the settings.
  final bool isPreview = false,
  super.key,
}) extends ConsumerWidget {
  static Route<void> buildPreviewRoute() =>
      buildScreenRoute(screen: const WelcomeScreen(isPreview: true));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = NightShift.of(context);
    final title = context.l10n.appTitle;
    final engineAt = title.indexOf(_kEngineName);

    final theme = NightShift.themeOf(context);
    final preferences = ref.read(chessComPreferencesProvider.notifier);
    Future<void> setUsername(String username) async {
      final navigator = Navigator.of(context);
      await preferences.setUsername(username);
      if (isPreview) navigator.popUntil((route) => route.isFirst);
    }

    return PlatformScaffold(
      // The picture at the top is dark in both themes.
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: ColoredBox(
          color: colors.background,
          child: SizedBox.expand(
            child: Stack(
              children: [
                Positioned.fill(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: .stretch,
                      children: [
                        // Room for the notch: one more row of the chessboard of the picture, which has
                        // four squares in its width.
                        SizedBox(
                          height: math.max(0.0, MediaQuery.paddingOf(context).top - 40.0),
                          child: const Row(
                            crossAxisAlignment: .stretch,
                            children: [
                              Expanded(child: ColoredBox(color: _kBoardLight)),
                              Expanded(child: ColoredBox(color: _kBoardDark)),
                              Expanded(child: ColoredBox(color: _kBoardLight)),
                              Expanded(child: ColoredBox(color: _kBoardDark)),
                            ],
                          ),
                        ),
                        // The picture is a square: its bottom, which is under the piece, is cut off.
                        AspectRatio(
                          aspectRatio: 1.0 / 0.88,
                          child: Image.asset(
                            'assets/images/chessdotstock_hero.png',
                            fit: .cover,
                            alignment: .topCenter,
                            excludeFromSemantics: true,
                          ),
                        ),
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(24.0, 24.0, 24.0, 24.0),
                              child: Column(
                                crossAxisAlignment: .stretch,
                                children: [
                                  // The name of the app, as a small logo above the title.
                                  Text.rich(
                                    TextSpan(
                                      children: [
                                        const TextSpan(text: 'chess'),
                                        TextSpan(
                                          text: '[dot]',
                                          style: TextStyle(color: colors.accentText),
                                        ),
                                        const TextSpan(text: 'stock'),
                                      ],
                                    ),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: .w700,
                                      letterSpacing: 0.2,
                                      color: colors.dim,
                                    ),
                                  ),
                                  const SizedBox(height: 10.0),
                                  Text.rich(
                                    TextSpan(
                                      children: engineAt < 0
                                          ? [TextSpan(text: title)]
                                          : [
                                              TextSpan(text: title.substring(0, engineAt)),
                                              TextSpan(
                                                text: _kEngineName,
                                                style: TextStyle(color: colors.accentText),
                                              ),
                                              TextSpan(
                                                text: title.substring(
                                                  engineAt + _kEngineName.length,
                                                ),
                                              ),
                                            ],
                                    ),
                                    style: TextStyle(
                                      fontSize: 34,
                                      height: 1.1,
                                      fontWeight: .w700,
                                      letterSpacing: -0.5,
                                      color: colors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 12.0),
                                  Text(
                                    context.l10n.appNoLoginRequired,
                                    style: TextStyle(fontSize: 16, color: colors.dim),
                                  ),
                                  const SizedBox(height: 32.0),
                                  Theme(
                                    data: theme.copyWith(
                                      filledButtonTheme: FilledButtonThemeData(
                                        style: theme.filledButtonTheme.style?.copyWith(
                                          minimumSize: const WidgetStatePropertyAll(
                                            Size.fromHeight(56.0),
                                          ),
                                        ),
                                      ),
                                    ),
                                    child: UsernameForm(
                                      label: context.l10n.appUsername,
                                      buttonLabel: context.l10n.appLoadGames,
                                      onFound: setUsername,
                                    ),
                                  ),
                                  const SizedBox(height: 20.0),
                                  Text(
                                    context.l10n.appExamples,
                                    style: TextStyle(fontSize: 14, color: colors.dim),
                                  ),
                                  const SizedBox(height: 10.0),
                                  Wrap(
                                    spacing: 6.0,
                                    runSpacing: 6.0,
                                    children: [
                                      for (final username in _kExamples)
                                        OutlinedButton(
                                          onPressed: () => setUsername(username),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: colors.ink,
                                            side: BorderSide(color: colors.line),
                                            shape: const StadiumBorder(),
                                            padding: const EdgeInsets.symmetric(horizontal: 12.0),
                                            minimumSize: const Size(0.0, 36.0),
                                            tapTargetSize: .shrinkWrap,
                                            textStyle: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: .w600,
                                            ),
                                          ),
                                          child: Text(username),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (isPreview)
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: IconButton.filledTonal(
                        // On the picture, which is dark in both themes.
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black.withValues(alpha: 0.45),
                          foregroundColor: Colors.white,
                        ),
                        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(CupertinoIcons.chevron_back),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
