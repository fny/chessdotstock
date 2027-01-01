import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_game.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_games_controller.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_repository.dart';
import 'package:lichess_mobile/src/styles/night_shift.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/chesscom/app_settings_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/game_tile.dart';
import 'package:lichess_mobile/src/view/chesscom/local_analysis_status.dart';
import 'package:lichess_mobile/src/view/chesscom/player_avatar.dart';
import 'package:lichess_mobile/src/view/chesscom/switch_player_sheet.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';

/// The games of a chess.com player, newest first.
class const GamesScreen({required final String username, super.key})
    extends ConsumerStatefulWidget {
  @override
  ConsumerState<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState() extends ConsumerState<GamesScreen> {
  ChessComTimeClass? _filter;

  /// The number of games on screen when older ones were last asked for.
  ///
  /// More are loaded by scrolling only if that found some, or a player without any game of
  /// [_filter] would have all their games downloaded.
  int? _countAtLastLoad;

  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    // When the app comes back from the background, not whenever it gets the focus.
    _lifecycleListener = AppLifecycleListener(
      onShow: () =>
          ref.read(chessComGamesControllerProvider(widget.username).notifier).checkForNewGames(),
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  List<ChessComGame> _filtered(ChessComGamesState? state) => [
    for (final game in state?.games ?? const <ChessComGame>[])
      if (_filter == null || game.timeClass == _filter) game,
  ];

  Future<void> _refresh() =>
      ref.refresh(chessComGamesControllerProvider(widget.username).future).then((_) {});

  void _loadMore(int count) {
    _countAtLastLoad = count;
    ref.read(chessComGamesControllerProvider(widget.username).notifier).loadMore(_filter);
  }

  @override
  Widget build(BuildContext context) {
    final asyncState = ref.watch(chessComGamesControllerProvider(widget.username));
    final games = _filtered(asyncState.value);

    return Theme(
      data: NightShift.themeOf(context),
      // For what this screen opens (sheets, menus) to have the same theme.
      child: Builder(
        builder: (context) => PlatformScaffold(
          plainList: true,
          appBar: PlatformAppBar(
            title: Semantics(
              button: true,
              hint: context.l10n.appSwitchPlayer,
              child: GestureDetector(
                behavior: .opaque,
                onTap: () => showSwitchPlayerSheet(context, ref),
                child: Padding(
                  // Leaves the height of the picture in the 44 points of the bar.
                  padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                  child: Row(
                    mainAxisSize: .min,
                    spacing: 8.0,
                    children: [
                      PlayerAvatar(username: widget.username, size: 28.0),
                      Flexible(child: Text(widget.username, overflow: .ellipsis)),
                      const Icon(Icons.expand_more, size: 20.0),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              SemanticIconButton(
                icon: const Icon(Icons.settings_outlined),
                semanticsLabel: context.l10n.settingsSettings,
                onPressed: () => Navigator.of(context).push(AppSettingsScreen.buildRoute()),
              ),
            ],
          ),
          bottomNavigationBar: const LocalAnalysisQueueBar(),
          body: switch (asyncState) {
            AsyncValue(:final value?) => RefreshIndicator.adaptive(
              edgeOffset: MediaQuery.paddingOf(context).top + kToolbarHeight,
              onRefresh: _refresh,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: games.length + 2,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _Filters(
                      isOffline: value.isOffline,
                      updatedAt: value.updatedAt,
                      missesLastGames: value.missesLastGames,
                      selected: _filter,
                      onSelected: (filter) => setState(() {
                        _filter = filter;
                        _countAtLastLoad = null;
                      }),
                    );
                  }
                  if (index <= games.length) {
                    final game = games[index - 1];
                    return ChessComGameTile(
                      game: game,
                      username: widget.username,
                      key: ValueKey(game.id),
                    );
                  }
                  return _Footer(
                    state: value,
                    isEmpty: games.isEmpty,
                    loadsByItself: _countAtLastLoad == null || games.length > _countAtLastLoad!,
                    onLoadMore: () => _loadMore(games.length),
                  );
                },
              ),
            ),
            AsyncError(:final error) => Center(
              child: Padding(
                padding: Styles.bodyPadding,
                child: Column(
                  mainAxisSize: .min,
                  spacing: 16.0,
                  children: [
                    Text(
                      error is ChessComPlayerNotFound
                          ? context.l10n.appPlayerNotFound(error.username)
                          : context.l10n.appGamesNotLoaded,
                      textAlign: .center,
                    ),
                    FilledButton.tonal(
                      onPressed: () =>
                          ref.invalidate(chessComGamesControllerProvider(widget.username)),
                      child: Text(context.l10n.retry),
                    ),
                    TextButton(
                      onPressed: () => showSwitchPlayerSheet(context, ref),
                      child: Text(context.l10n.appSwitchPlayer),
                    ),
                  ],
                ),
              ),
            ),
            _ => const Center(child: CircularProgressIndicator.adaptive()),
          },
        ),
      ),
    );
  }
}

class const _Filters({
  required final bool isOffline,
  required final DateTime? updatedAt,

  /// Whether the player finished a game that chess.com does not list yet.
  required final bool missesLastGames,
  required final ChessComTimeClass? selected,
  required final void Function(ChessComTimeClass? timeClass) onSelected,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
          child: Row(
            spacing: 8.0,
            children: [
              for (final timeClass in [null, ...ChessComTimeClass.values])
                ChoiceChip(
                  label: Text(timeClass?.label(context.l10n) ?? context.l10n.appAll),
                  showCheckmark: false,
                  selected: timeClass == selected,
                  onSelected: (_) => onSelected(timeClass),
                ),
            ],
          ),
        ),
        if (isOffline)
          Padding(padding: Styles.bodyPadding, child: Text(context.l10n.appOffline))
        else if (updatedAt case final updatedAt?)
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 4.0),
            // Chess.com makes the list of the games of a player again from time to time, not when a
            // game ends: the notice says why the last games can be missing, or that they are.
            child: Text(
              [
                context.l10n.appLastUpdate(_updateLabel(updatedAt)),
                if (missesLastGames)
                  context.l10n.appNewerGamesNotPublished
                else
                  context.l10n.appLastUpdateNotice,
              ].join('\n'),
              style: TextStyle(fontSize: 13.0, color: textShade(context, Styles.subtitleOpacity)),
            ),
          ),
      ],
    );
  }
}

/// The time of an update, with its day if it was not today: `10:09 PM`, `Dec 24, 10:09 PM`.
String _updateLabel(DateTime date) {
  final time = DateFormat.jm().format(date);
  return DateUtils.isSameDay(date, DateTime.now())
      ? time
      : '${DateFormat.MMMd().format(date)}, $time';
}

/// The end of the list, which loads older games when it is scrolled into view.
class const _Footer({
  required final ChessComGamesState state,
  required final bool isEmpty,
  required final bool loadsByItself,
  required final VoidCallback onLoadMore,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    if (state.hasMore && !state.isLoadingMore && state.loadMoreError == null && loadsByItself) {
      WidgetsBinding.instance.addPostFrameCallback((_) => onLoadMore());
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
      child: Column(
        spacing: 8.0,
        children: [
          if (!state.hasMore)
            Text(isEmpty ? context.l10n.noGameFound : context.l10n.appAllGamesShown)
          else if (state.isLoadingMore || (loadsByItself && state.loadMoreError == null))
            const CircularProgressIndicator.adaptive()
          else ...[
            Text(
              state.loadMoreError != null
                  ? context.l10n.appOlderGamesNotLoaded
                  : isEmpty
                  ? context.l10n.appNoRecentGames
                  : context.l10n.appNoOtherRecentGames,
            ),
            FilledButton.tonal(
              onPressed: onLoadMore,
              child: Text(
                state.loadMoreError != null ? context.l10n.retry : context.l10n.appLookFurtherBack,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
