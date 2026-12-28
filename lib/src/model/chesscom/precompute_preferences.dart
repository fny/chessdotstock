import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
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
enum PrecomputeStrength(final int nodes) {
  quick(100000),
  standard(400000),
  advanced(1000000),
  deep(5000000),
  max(20000000),

  /// The limit is set by hand: see [PrecomputePrefs.customLimit].
  custom(0);

  String label(AppLocalizations l10n) => switch (this) {
    quick => l10n.appLevelQuick,
    standard => l10n.appLevelStandard,
    advanced => l10n.appLevelAdvanced,
    deep => l10n.appLevelDeep,
    max => l10n.appLevelMaximum,
    custom => l10n.appLevelCustom,
  };

  String description(AppLocalizations l10n) => switch (this) {
    quick => l10n.appLevelQuickInfo,
    standard => l10n.appLevelStandardInfo,
    advanced => l10n.appLevelAdvancedInfo,
    deep => l10n.appLevelDeepInfo,
    max => l10n.appLevelMaximumInfo,
    custom => l10n.appLevelCustomInfo,
  };
}

/// The kind of limit of [PrecomputeStrength.custom].
enum PrecomputeLimitKind() {
  nodes,
  depth,
  time;

  String label(AppLocalizations l10n) => switch (this) {
    nodes => l10n.appNodes,
    depth => l10n.appDepth,
    time => l10n.appTime,
  };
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
    // This level was saved as `strong` before it had this name: the fallback reads it correctly.
    @Default(PrecomputeStrength.advanced)
    @JsonKey(unknownEnumValue: PrecomputeStrength.advanced)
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

  /// What [searchLimit] is, as it is stored with an analysis. It is not for the user, who sees
  /// [limitLabel].
  String get limitDescription => switch (searchLimit) {
    NodesLimit(:final nodes) => '${nodeCountLabel(nodes)} nodes per position',
    DepthLimit(:final depth) => 'depth $depth',
    MoveTimeLimit(:final duration) => '${secondsLabel(duration.inMilliseconds)} per position',
    InfiniteLimit() => 'no limit',
  };

  /// What [searchLimit] is, for the user.
  String limitLabel(AppLocalizations l10n) => limitDescriptionLabel(l10n, limitDescription);

  /// The name of the level and its limit, for the user.
  String levelLabel(AppLocalizations l10n) => '${strength.label(l10n)} • ${limitLabel(l10n)}';
}

String nodeCountLabel(int nodes) => nodes >= 1000000 ? '${nodes ~/ 1000000}M' : '${nodes ~/ 1000}k';

/// A number of seconds without needless decimals: `0.25s`, `1s`.
String secondsLabel(num milliseconds) =>
    milliseconds % 1000 == 0 ? '${milliseconds ~/ 1000}s' : '${milliseconds / 1000}s';

/// The engine of an analysis made only of evaluations of the Lichess cloud.
const kLichessCloudEngine = 'Lichess cloud';

/// A [PrecomputePrefs.limitDescription], in the language of [l10n].
String limitDescriptionLabel(AppLocalizations l10n, String description) {
  final words = description.split(' ');
  return switch (words) {
    [final nodes, 'nodes', 'per', 'position'] => l10n.appNodesPerPositionX(nodes),
    [final time, 'per', 'position'] => l10n.appPerPositionX(time),
    ['depth', final depth] => l10n.depthX(depth),
    _ => description,
  };
}

/// The engine of a stored analysis, `Stockfish 19, 1M nodes per position`, in the language of
/// [l10n].
String analysisEngineLabel(AppLocalizations l10n, String engine) {
  if (engine == kLichessCloudEngine) return l10n.appLichessCloud;
  final comma = engine.indexOf(', ');
  if (comma < 0) return engine;
  return '${engine.substring(0, comma)}, '
      '${limitDescriptionLabel(l10n, engine.substring(comma + 2))}';
}
