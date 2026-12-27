import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/engine/engine.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';

part 'precompute_preferences.freezed.dart';
part 'precompute_preferences.g.dart';

/// A provider for the settings of the analysis of whole games.
final precomputePreferencesProvider = NotifierProvider<PrecomputePreferences, PrecomputePrefs>(
  PrecomputePreferences.new,
  name: 'PrecomputePreferencesProvider',
);

/// How long the engine thinks about each position of a game.
///
/// Counting nodes rather than seconds gives the same analysis on every device, however fast.
enum PrecomputeStrength(final String label, final String description, final int nodes) {
  quick('Quick', 'Finds the obvious mistakes', 100000),
  standard('Standard', 'A good balance', 400000),
  strong('Strong', 'Similar to a Lichess analysis', 1000000),
  deep('Deep', 'For complex positions', 5000000),
  max('Maximum', 'Slow, and hard on the battery', 20000000),

  /// The limit is set by hand: see [PrecomputePrefs.customLimit].
  custom('Custom', 'Set your own limit', 0),
}

/// The kind of limit of [PrecomputeStrength.custom].
enum PrecomputeLimitKind(final String label) {
  nodes('Nodes'),
  depth('Depth'),
  time('Time'),
}

const kPrecomputeNodesChoices = [
  50000,
  100000,
  200000,
  400000,
  700000,
  1000000,
  2000000,
  3000000,
  5000000,
  10000000,
  20000000,
  50000000,
];

const kPrecomputeDepthChoices = [10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30];

/// In milliseconds.
const kPrecomputeTimeChoices = [100, 250, 500, 1000, 2000, 3000, 5000, 10000, 20000, 30000];

class PrecomputePreferences()
    extends Notifier<PrecomputePrefs>
    with PreferencesStorage<PrecomputePrefs> {
  @override
  final prefCategory = PrefCategory.precompute;

  @override
  PrecomputePrefs get defaults => const PrecomputePrefs();

  @override
  PrecomputePrefs fromJson(Map<String, dynamic> json) => PrecomputePrefs.fromJson(json);

  @override
  PrecomputePrefs build() => fetch();

  Future<void> setStrength(PrecomputeStrength strength) => save(state.copyWith(strength: strength));

  Future<void> setLimitKind(PrecomputeLimitKind kind) => save(state.copyWith(limitKind: kind));

  Future<void> setNodes(int nodes) => save(state.copyWith(nodes: nodes));

  Future<void> setDepth(int depth) => save(state.copyWith(depth: depth));

  Future<void> setMilliseconds(int milliseconds) =>
      save(state.copyWith(milliseconds: milliseconds));

  Future<void> toggleCloud() => save(state.copyWith(useCloud: !state.useCloud));
}

@Freezed(fromJson: true, toJson: true)
sealed class const PrecomputePrefs._() with _$PrecomputePrefs implements Serializable {
  const factory({
    @Default(PrecomputeStrength.strong)
    @JsonKey(unknownEnumValue: PrecomputeStrength.strong)
    PrecomputeStrength strength,
    @Default(PrecomputeLimitKind.nodes)
    @JsonKey(unknownEnumValue: PrecomputeLimitKind.nodes)
    PrecomputeLimitKind limitKind,
    @Default(1000000) int nodes,
    @Default(18) int depth,
    @Default(1000) int milliseconds,

    /// Whether to use the evaluations that lichess.org already has, instead of computing them.
    @Default(true) bool useCloud,
  }) = _PrecomputePrefs;

  factory fromJson(Map<String, dynamic> json) => _$PrecomputePrefsFromJson(json);

  /// The limit of the search of each position.
  SearchLimit get searchLimit => strength == PrecomputeStrength.custom
      ? switch (limitKind) {
          PrecomputeLimitKind.nodes => SearchLimit.nodes(nodes),
          PrecomputeLimitKind.depth => SearchLimit.depth(depth),
          PrecomputeLimitKind.time => SearchLimit.movetime(Duration(milliseconds: milliseconds)),
        }
      : SearchLimit.nodes(strength.nodes);

  /// What [searchLimit] is, for the user.
  String get limitLabel => searchLimitLabel(searchLimit);

  /// The name of the level and its limit, for the user.
  String get levelLabel => '${strength.label} • $limitLabel';
}

String nodeCountLabel(int nodes) => nodes >= 1000000 ? '${nodes ~/ 1000000}M' : '${nodes ~/ 1000}k';

/// A number of seconds without needless decimals: `0.25s`, `1s`.
String secondsLabel(num milliseconds) =>
    milliseconds % 1000 == 0 ? '${milliseconds ~/ 1000}s' : '${milliseconds / 1000}s';

String searchLimitLabel(SearchLimit limit) => switch (limit) {
  NodesLimit(:final nodes) => '${nodeCountLabel(nodes)} nodes per position',
  DepthLimit(:final depth) => 'depth $depth',
  MoveTimeLimit(:final duration) => '${secondsLabel(duration.inMilliseconds)} per position',
  InfiniteLimit() => 'no limit',
};
