import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_preferences.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/chesscom/player_avatar.dart';
import 'package:lichess_mobile/src/view/chesscom/username_form.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Asks whose games to show, above the current screen. Goes to these games once there is an answer.
Future<void> showSwitchPlayerSheet(BuildContext context, WidgetRef ref) async {
  final preferences = ref.read(chessComPreferencesProvider.notifier);
  final navigator = Navigator.of(context);
  final username = await showAdaptiveBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _SwitchPlayerSheet(),
  );
  if (username == null) return;
  if (navigator.mounted) navigator.popUntil((route) => route.isFirst);
  await preferences.setUsername(username);
}

class const _SwitchPlayerSheet() extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(chessComPreferencesProvider);
    // By name, for a player to stay in the same place: the saved order is the order of use.
    final usernames = [...prefs.recentUsernames]
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    void select(String username) => Navigator.of(context).pop(username);

    return BottomSheetScrollableContainer(
      // The sheet does not avoid the keyboard by itself.
      padding: EdgeInsets.only(top: 20.0, bottom: 16.0 + MediaQuery.viewInsetsOf(context).bottom),
      children: [
        Text(
          context.l10n.appSwitchPlayer,
          textAlign: .center,
          style: const TextStyle(fontSize: 18, fontWeight: .bold),
        ),
        const SizedBox(height: 8.0),
        for (final username in usernames)
          if (username == prefs.player)
            ListTile(
              selected: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20.0),
              leading: PlayerAvatar(username: username, size: 36.0),
              title: Text(username, maxLines: 1, overflow: .ellipsis),
              trailing: const Icon(Icons.check),
              onTap: () => Navigator.of(context).pop(),
            )
          else
            Dismissible(
              key: ValueKey(username),
              direction: .endToStart,
              background: ColoredBox(
                color: ColorScheme.of(context).error,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Align(
                    alignment: .centerRight,
                    child: Text(
                      context.l10n.studyRemove,
                      style: TextStyle(color: ColorScheme.of(context).onError, fontWeight: .bold),
                    ),
                  ),
                ),
              ),
              onDismissed: (_) => ref.read(chessComPreferencesProvider.notifier).forget(username),
              child: Semantics(
                customSemanticsActions: {
                  CustomSemanticsAction(label: context.l10n.studyRemove): () =>
                      ref.read(chessComPreferencesProvider.notifier).forget(username),
                },
                child: ListTile(
                  contentPadding: const EdgeInsets.only(left: 20.0, right: 8.0),
                  leading: PlayerAvatar(username: username, size: 36.0),
                  title: Text(username, maxLines: 1, overflow: .ellipsis),
                  trailing: IconButton(
                    tooltip: context.l10n.studyRemove,
                    icon: const Icon(Icons.close),
                    color: ColorScheme.of(context).onSurfaceVariant,
                    onPressed: () =>
                        ref.read(chessComPreferencesProvider.notifier).forget(username),
                  ),
                  onTap: () => select(username),
                ),
              ),
            ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 8.0),
          child: UsernameForm(
            label: context.l10n.appAnotherUsername,
            buttonLabel: context.l10n.appAddPlayer,
            onFound: select,
          ),
        ),
      ],
    );
  }
}
