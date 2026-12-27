import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_preferences.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/chesscom/username_form.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';

/// The first screen of a new user, which asks whose chess.com games to load.
class const WelcomeScreen({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PlatformScaffold(
      // Centered, also when the keyboard leaves little room.
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: Styles.bodyPadding,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: .stretch,
                children: [
                  Center(
                    child: ClipRSuperellipse(
                      borderRadius: const BorderRadius.all(Radius.circular(22.0)),
                      child: Image.asset(
                        'assets/images/chessdotstock.png',
                        width: 96.0,
                        height: 96.0,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24.0),
                  Padding(
                    // Keeps "with Stockfish" together on the second line on the widest phones.
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text(
                      context.l10n.appTitle,
                      style: const TextStyle(fontSize: 26, fontWeight: .bold),
                      textAlign: .center,
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    context.l10n.appRunsOnDevice,
                    textAlign: .center,
                    style: TextStyle(color: ColorScheme.of(context).onSurfaceVariant),
                  ),
                  const SizedBox(height: 32.0),
                  UsernameForm(
                    label: context.l10n.appUsername,
                    buttonLabel: context.l10n.appLoadGames,
                    onFound: ref.read(chessComPreferencesProvider.notifier).setUsername,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
