import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_preferences.dart';
import 'package:lichess_mobile/src/view/chesscom/games_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/welcome_screen.dart';
import 'package:material_ui/material_ui.dart';

/// The first screen: the games of a player, once we know which one.
class const ChessComHomeScreen({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final username = ref.watch(chessComPreferencesProvider.select((prefs) => prefs.player));
    return username == null
        ? const WelcomeScreen()
        : GamesScreen(username: username, key: ValueKey(username));
  }
}
