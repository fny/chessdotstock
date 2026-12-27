import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/l10n/l10n.dart' show AppLocalizations;

part 'player.freezed.dart';
part 'player.g.dart';

@freezed
sealed class const Player._() with _$Player {
  const factory({
    String? name,
    int? rating,
    int? ratingDiff,

    /// Post game player analysis summary
    PlayerAnalysis? analysis,
  }) = _Player;

  /// Returns the name of the player.
  String displayName(AppLocalizations l10n) => name ?? l10n.anonymous;
}

typedef PhaseAccuracies = ({int? opening, int? middlegame, int? endgame});

@Freezed(fromJson: true, toJson: true)
sealed class PlayerAnalysis with _$PlayerAnalysis {
  const factory({
    required int inaccuracies,
    required int mistakes,
    required int blunders,
    int? acpl,
    int? accuracy,
    PhaseAccuracies? phases,
  }) = _PlayerAnalysis;

  factory fromJson(Map<String, dynamic> json) => _$PlayerAnalysisFromJson(json);
}

typedef PlayersAnalysis = ({PlayerAnalysis white, PlayerAnalysis black});
