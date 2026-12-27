import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/explorer/opening_explorer.dart';
import 'package:lichess_mobile/src/model/explorer/opening_explorer_preferences.dart';
import 'package:lichess_mobile/src/model/explorer/opening_explorer_repository.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/theme.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/explorer/explorer_request_throttle.dart';
import 'package:lichess_mobile/src/view/explorer/opening_explorer_widgets.dart';
import 'package:lichess_mobile/src/widgets/shimmer.dart';
import 'package:material_ui/material_ui.dart';

/// Displays an opening explorer for the given position.
///
/// It shows the top moves, games, and recent games for the given position in a list view.
/// By default, the view is scrollable, but it can be disabled by setting [scrollable] to false.
///
/// This widget is meant to be embedded in the analysis, broadcast, and study screens.
///
/// Network requests are throttled ([ExplorerRequestThrottle]).
class const OpeningExplorerView({
  required final Side pov,
  required final Position position,
  required final void Function(Move) onMoveSelected,
  final Opening? opening,
  final bool scrollable = true,

  /// Whether to display recent and top games in the explorer.
  final bool shouldDisplayGames = true,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<OpeningExplorerView> createState() => _OpeningExplorerState();
}

class _OpeningExplorerState()
    extends ConsumerState<OpeningExplorerView>
    with ExplorerRequestThrottle {
  final Map<({String fen, OpeningExplorerPrefs prefs}), OpeningExplorerEntry> cache = {};

  /// Last explorer content shown, displayed under a loading indicator while the new content is
  /// being fetched.
  List<Widget>? lastExplorerWidgets;

  @override
  Position positionOf(OpeningExplorerView widget) => widget.position;

  void _onExplorerMoveSelected(Move move) {
    onExplorerMoveSelected();
    widget.onMoveSelected(move);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.position.ply >= 50) {
      return _buildListView(children: [ExplorerMessage(context.l10n.maxDepthReached)]);
    }

    final isOnline = ref.watch(isDeviceOnlineProvider);
    if (!isOnline) {
      return _buildListView(
        children: [ExplorerMessage(context.l10n.mobileOpeningExplorerNotAvailableOffline)],
      );
    }

    final prefs = ref.watch(openingExplorerPreferencesProvider);
    // The other databases of Lichess, which know the variants, are for its users only.
    final variant = Variant.fromRule(widget.position.rule);
    if (variant != .standard && variant != .fromPosition) {
      return _buildListView(
        children: [const ExplorerMessage('There is no opening database for this variant.')],
      );
    }

    final fen = widget.position.fen;
    final cacheKey = (fen: fen, prefs: prefs);
    final cacheOpeningExplorer = cache[cacheKey];
    final openingExplorerAsync = cacheOpeningExplorer != null
        ? AsyncValue.data(cacheOpeningExplorer)
        : isThrottled
        ? const AsyncValue<OpeningExplorerEntry>.loading()
        : ref.watch(openingExplorerProvider(fen));

    if (cacheOpeningExplorer == null && !isThrottled) {
      ref.listen(openingExplorerProvider(fen), (_, curAsync) {
        curAsync.whenData((cur) {
          cache[cacheKey] = cur;
        });
      });
    }

    switch (openingExplorerAsync) {
      case AsyncData(:final value):
        final topGames = value.topGames;
        final recentGames = value.recentGames;

        final ply = widget.position.ply;

        final children = [
          OpeningExplorerMoveTable(
            moves: value.moves,
            whiteWins: value.white,
            draws: value.draws,
            blackWins: value.black,
            onMoveSelected: _onExplorerMoveSelected,
          ),
          if (widget.shouldDisplayGames && topGames != null && topGames.isNotEmpty) ...[
            OpeningExplorerHeaderTile(
              key: const Key('topGamesHeader'),
              child: Text(context.l10n.topGames),
            ),
            ...List.generate(topGames.length, (int index) {
              return OpeningExplorerGameTile(
                pov: widget.pov,
                key: Key('top-game-${topGames.get(index).id}'),
                game: topGames.get(index),
                color: index.isEven ? context.lichessTheme.rowEven : context.lichessTheme.rowOdd,
                ply: ply,
              );
            }, growable: false),
          ],
          if (widget.shouldDisplayGames && recentGames != null && recentGames.isNotEmpty) ...[
            OpeningExplorerHeaderTile(
              key: const Key('recentGamesHeader'),
              child: Text(context.l10n.recentGames),
            ),
            ...List.generate(recentGames.length, (int index) {
              return OpeningExplorerGameTile(
                pov: widget.pov,
                key: Key('recent-game-${recentGames.get(index).id}'),
                game: recentGames.get(index),
                color: index.isEven ? context.lichessTheme.rowEven : context.lichessTheme.rowOdd,
                ply: ply,
              );
            }, growable: false),
          ],
        ];

        return _buildListView(children: children);
      case AsyncError(:final error):
        debugPrint('SEVERE: [OpeningExplorerView] could not load opening explorer data; $error');
        final message = ref.watch(isDeviceOnlineProvider)
            ? 'Could not load opening explorer data.'
            : context.l10n.mobileOpeningExplorerNotAvailableOffline;
        return _buildListView(children: [ExplorerMessage(message)]);
      case _:
        return _buildListView(isLoading: true, children: lastExplorerWidgets ?? _loadingChildren);
    }
  }

  static const List<Widget> _loadingChildren = [
    Shimmer(child: ShimmerLoading(isLoading: true, child: OpeningExplorerMoveTable.loading())),
  ];

  /// Builds the explorer list, always prepending the [OpeningNameHeader] (when
  /// an opening is known) so the opening name stays visible in every state.
  ///
  /// Unless [isLoading], the [children] are kept to be shown while the next position loads, whether
  /// they show data, an error or a message.
  Widget _buildListView({required List<Widget> children, bool isLoading = false}) {
    if (!isLoading) lastExplorerWidgets = children;
    return _ExplorerListView(
      scrollable: widget.scrollable,
      isLoading: isLoading,
      children: [
        if (widget.opening != null) OpeningNameHeader(opening: widget.opening!),
        ...children,
      ],
    );
  }
}

class const _ExplorerListView({
  required final List<Widget> children,
  required final bool isLoading,
  required final bool scrollable,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final loadingOverlay = Positioned.fill(
      child: IgnorePointer(
        ignoring: !isLoading,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          curve: Curves.fastOutSlowIn,
          opacity: isLoading ? 0.20 : 0.0,
          child: ColoredBox(color: brightness == Brightness.dark ? Colors.black : Colors.white),
        ),
      ),
    );

    return Stack(
      children: [
        if (scrollable)
          ListView(
            // Scrolls under a bar floating over it.
            padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
            children: children,
          )
        else
          ListBody(children: children),
        loadingOverlay,
      ],
    );
  }
}
