/// A port of the way lichess.org turns raw engine output into a computer analysis.
///
/// The Lichess server receives evaluations from its engine clients (fishnet) and computes from them
/// the judgments (inaccuracy, mistake, blunder), the accuracy, the average centipawn loss and the
/// game phases. Doing the same here, from evaluations computed on this device, gives the analysis
/// screens the exact data they get from the server.
///
/// Ported from https://github.com/lichess-org/lila (AGPL-3.0: `modules/tree`, `modules/analyze`,
/// `modules/fishnet`) and https://github.com/lichess-org/scalachess (MIT: `Divider`, `WinPercent`).
library;

import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:dartchess/dartchess.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:meta/meta.dart';

/// The longest variation attached to a judgment.
const kMaxVariationPlies = 12;

/// What the engine says about one position, from the point of view of white.
@immutable
class const PositionEval({
  final int? cp,

  /// Moves before mate: positive if white mates. 0 if the side to move is checkmated.
  final int? mate,

  /// The best line from the position, in UCI notation.
  final List<String> pv = const [],
}) {
  this : assert((cp == null) != (mate == null));

  factory fromJson(Map<String, dynamic> json) => PositionEval(
    cp: json['cp'] as int?,
    mate: json['mate'] as int?,
    pv: (json['pv'] as String? ?? '').split(' ').where((move) => move.isNotEmpty).toList(),
  );

  Map<String, dynamic> toJson() => {
    'cp': ?cp,
    'mate': ?mate,
    if (pv.isNotEmpty) 'pv': pv.join(' '),
  };
}

enum Judgment(final String label, final int nag) {
  inaccuracy('Inaccuracy', 6),
  mistake('Mistake', 2),
  blunder('Blunder', 4),
}

/// The indexes of the positions where the middlegame and the endgame start.
typedef GamePhases = ({int? middle, int? end});

/// The analysis of a game, complete or not.
class LilaAnalysis({
  /// The positions of the game, starting with the initial one.
  required final List<Position> positions,

  /// The moves of the game: `moves[i]` leads from `positions[i]` to `positions[i + 1]`.
  required final List<SanMove> moves,

  /// The evaluation of each position, null when it is not known yet.
  required final List<PositionEval?> evals,
}) {
  this : assert(positions.length == moves.length + 1 && evals.length == positions.length);

  late final List<_MoveInfo> _infos = [for (var i = 0; i < moves.length; i++) _moveInfo(i)];

  late final GamePhases phases = divideGame(positions);

  bool get isComplete => evals.every((eval) => eval != null);

  int get _startPly => positions.first.ply;

  /// The analysis in the format of the Lichess game export: the `analysis`, `players` and
  /// `division` fields of `GET /game/export/{id}`.
  ///
  /// The analysis must be complete.
  ({
    List<Map<String, dynamic>> moves,
    Map<Side, Map<String, dynamic>> players,
    Map<String, int> division,
  })
  toExportJson() {
    assert(isComplete);
    return (
      moves: [
        for (final info in _infos)
          {
            'eval': ?info.eval?.cp,
            'mate': ?info.eval?.mate,
            if (info.variation.isNotEmpty) ...{
              'best': info.best,
              'variation': info.variation.map((move) => move.san).join(' '),
            },
            if (info.judgment case final judgment?)
              'judgment': {'name': judgment.label, 'comment': info.comment},
          },
      ],
      players: {for (final side in Side.values) side: _playerJson(side)},
      division: _divisionJson,
    );
  }

  /// The analysis in the format of the `analysisProgress` event of the Lichess game socket.
  Map<String, dynamic> toProgressEvent(String gameId) => {
    'tree': _treeJson(),
    'division': _divisionJson,
    'analysis': {'id': gameId, 'white': _playerJson(Side.white), 'black': _playerJson(Side.black)},
  };

  Map<String, int> get _divisionJson => {
    if (phases.middle case final middle?) 'middle': _startPly + middle,
    if (phases.end case final end?) 'end': _startPly + end,
  };

  _MoveInfo _moveInfo(int index) {
    final before = evals[index];
    final after = evals[index + 1];
    if (before == null || after == null) return _MoveInfo(eval: after);

    final best = before.pv.firstOrNull;
    if (best == null || _isSameMove(positions[index], best, moves[index].move)) {
      return _MoveInfo(eval: after);
    }

    final advice = _judge(before, after, positions[index].turn);
    // Like on the server, the variation is only kept to illustrate a judgment.
    if (advice == null) return _MoveInfo(eval: after);

    final variation = _sanLine(positions[index], before.pv);
    if (variation.isEmpty) return _MoveInfo(eval: after);

    return _MoveInfo(
      eval: after,
      best: variation.first.move.uci,
      variation: variation,
      judgment: advice.judgment,
      comment: '${advice.description}. ${variation.first.san} was best.',
    );
  }

  Map<String, dynamic> _playerJson(Side side) {
    int count(Judgment judgment) => _infos
        .whereIndexed((i, info) => info.judgment == judgment && positions[i].turn == side)
        .length;

    return {
      'inaccuracy': count(Judgment.inaccuracy),
      'mistake': count(Judgment.mistake),
      'blunder': count(Judgment.blunder),
      'acpl': ?_averageCentipawnLoss(side),
      'accuracy': ?_gameAccuracy(0, evals.length)[side]?.round(),
      if (_phaseAccuracies(side) case final accuracies when accuracies.isNotEmpty)
        'phases': accuracies,
    };
  }

  int? _averageCentipawnLoss(Side side) {
    final losses = [
      for (var i = 0; i < moves.length; i++)
        if (positions[i].turn == side)
          if ((_ceiledCp(i), _ceiledCp(i + 1)) case (final before?, final after?))
            math.max(0, (after - before) * (side == Side.white ? -1 : 1)),
    ];
    return losses.isEmpty ? null : losses.average.round();
  }

  Map<String, int> _phaseAccuracies(Side side) {
    final middle = phases.middle;
    if (middle == null) return const {};

    String phaseOf(int index) => index < middle
        ? 'opening'
        : phases.end != null && index >= phases.end!
        ? 'endgame'
        : 'middlegame';

    final accuracies = <String, int>{};
    for (final phase in const ['opening', 'middlegame', 'endgame']) {
      final indexes = [
        for (var i = 0; i < evals.length; i++)
          if (phaseOf(i) == phase || phaseOf(i + 1) == phase) i,
      ];
      // Like on the server, a phase that starts with the last move of the game has no accuracy.
      if (!indexes.any((i) => i < moves.length && phaseOf(i) == phase)) continue;
      final accuracy = _gameAccuracy(indexes.first, indexes.last + 1)[side];
      if (accuracy != null) accuracies[phase] = accuracy.round();
    }
    return accuracies;
  }

  /// The accuracy of each player, in percent, over the positions from [start] to [end] (excluded):
  /// the mean of the volatility-weighted mean and the harmonic mean of the move accuracies.
  Map<Side, double?> _gameAccuracy(int start, int end) {
    final winPercents = [
      for (var i = start; i < end; i++)
        if (_ceiledCp(i) case final cp?) 50 + 50 * winningChances(cp) else null,
    ];
    final windowSize = ((winPercents.length - 1) ~/ 10).clamp(2, 8);
    final windows = [
      for (var i = 0; i < math.min(windowSize, winPercents.length) - 2; i++)
        winPercents.take(windowSize).toList(),
      if (winPercents.length <= windowSize)
        winPercents
      else
        for (var i = 0; i + windowSize <= winPercents.length; i++)
          winPercents.sublist(i, i + windowSize),
    ];

    final accuracies = <Side, List<({double accuracy, double weight})>>{
      Side.white: [],
      Side.black: [],
    };
    for (var i = 0; i < math.min(winPercents.length - 1, windows.length); i++) {
      final before = winPercents[i];
      final after = winPercents[i + 1];
      final window = windows[i];
      if (before == null || after == null || window.contains(null)) continue;
      final side = positions[start + i].turn;
      accuracies[side]!.add((
        accuracy: side == Side.white ? moveAccuracy(before, after) : moveAccuracy(after, before),
        weight: _standardDeviation(window.nonNulls.toList()).clamp(0.5, 12.0),
      ));
    }

    return accuracies.map((side, moves) {
      if (moves.isEmpty) return MapEntry(side, null);
      final weightedMean =
          moves.map((move) => move.accuracy * move.weight).sum /
          moves.map((move) => move.weight).sum;
      final harmonicMean = moves.length / moves.map((move) => 1 / math.max(1.0, move.accuracy)).sum;
      return MapEntry(side, (weightedMean + harmonicMean) / 2);
    });
  }

  /// The evaluation of the position [index] in centipawns for white, between -1000 and 1000. A mate
  /// is worth the maximum.
  int? _ceiledCp(int index) => switch (evals[index]) {
    null => null,
    PositionEval(:final cp?) => cp.clamp(-1000, 1000),
    PositionEval(mate: 0) => positions[index].turn == Side.white ? -1000 : 1000,
    PositionEval(:final mate) => mate! > 0 ? 1000 : -1000,
  };

  Map<String, dynamic> _treeJson() {
    // Built backwards, as each node holds its children.
    Map<String, dynamic>? child;
    for (var i = positions.length - 1; i >= 0; i--) {
      final info = i > 0 ? _infos[i - 1] : null;
      final eval = evals[i];
      final variation = i < moves.length ? _infos[i].variation : const <SanMove>[];
      child = {
        'ply': positions[i].ply,
        if (i > 0) ...{'uci': moves[i - 1].move.uci, 'san': moves[i - 1].san},
        if (eval != null && eval.mate != 0)
          'eval': {'cp': ?eval.cp, 'mate': ?eval.mate, 'best': ?info?.best},
        if (info?.judgment case final judgment?) ...{
          'glyphs': [
            {'id': judgment.nag},
          ],
          'comments': [
            {'text': info!.comment},
          ],
        },
        'children': [
          ?child,
          if (variation.isNotEmpty) _variationJson(positions[i].ply + 1, variation),
        ],
      };
    }
    return child!;
  }

  Map<String, dynamic> _variationJson(int ply, List<SanMove> line) => {
    'ply': ply,
    'uci': line.first.move.uci,
    'san': line.first.san,
    'children': [if (line.length > 1) _variationJson(ply + 1, line.sublist(1))],
  };
}

/// What there is to say about a move of the game.
class const _MoveInfo({
  /// The evaluation of the position after the move.
  final PositionEval? eval,

  /// The best move, in UCI notation, if there is a [judgment].
  final String? best,
  final List<SanMove> variation = const [],
  final Judgment? judgment,
  final String? comment,
});

typedef _Advice = ({Judgment judgment, String description});

/// Judges the move of [side] that changed the evaluation from [before] to [after].
_Advice? _judge(PositionEval before, PositionEval after, Side side) {
  if ((before.cp, after.cp) case (final cpBefore?, final cpAfter?)) {
    final delta =
        (winningChances(cpAfter) - winningChances(cpBefore)) * (side == Side.white ? -1 : 1);
    final judgment = switch (delta) {
      >= 0.3 => Judgment.blunder,
      >= 0.2 => Judgment.mistake,
      >= 0.1 => Judgment.inaccuracy,
      _ => null,
    };
    return judgment != null ? (judgment: judgment, description: judgment.label) : null;
  }

  int pov(int value) => side == Side.white ? value : -value;
  final cpBefore = before.cp != null ? pov(before.cp!) : null;
  final cpAfter = after.cp != null ? pov(after.cp!) : null;
  final mateBefore = before.mate != null ? pov(before.mate!) : null;
  // A mate in 0 is the opponent being checkmated by the move: there is nothing to say about it.
  if (after.mate == 0) return null;
  final mateAfter = after.mate != null ? pov(after.mate!) : null;

  if (cpBefore != null && mateAfter != null && mateAfter < 0) {
    return (
      judgment: cpBefore < -999
          ? Judgment.inaccuracy
          : cpBefore < -700
          ? Judgment.mistake
          : Judgment.blunder,
      description: 'Checkmate is now unavoidable',
    );
  }
  if (mateBefore != null && mateBefore > 0 && (mateAfter == null || mateAfter < 0)) {
    return (
      judgment: (cpAfter ?? 0) > 999
          ? Judgment.inaccuracy
          : (cpAfter ?? 0) > 700
          ? Judgment.mistake
          : Judgment.blunder,
      description: 'Lost forced checkmate sequence',
    );
  }
  return null;
}

/// How likely white is to win, between -1 and 1. See https://lichess.org/page/accuracy.
double winningChances(int cp) => (2 / (1 + math.exp(-0.00368208 * cp)) - 1).clamp(-1.0, 1.0);

/// The accuracy of a move, in percent, from the winning percentages of its player before and after.
double moveAccuracy(double before, double after) {
  if (after >= before) return 100;
  final raw =
      103.1668100711649 * math.exp(-0.04354415386753951 * (before - after)) - 3.166924740191411;
  // One more for the uncertainty of the analysis.
  return (raw + 1).clamp(0.0, 100.0);
}

double _standardDeviation(List<double> values) {
  final mean = values.average;
  return math.sqrt(values.map((value) => (value - mean) * (value - mean)).average);
}

bool _isSameMove(Position position, String uci, Move played) {
  final move = Move.parse(uci);
  return move != null && position.normalizeMove(move) == position.normalizeMove(played);
}

/// The legal beginning of the [line] played from [position].
List<SanMove> _sanLine(Position position, List<String> line) {
  final moves = <SanMove>[];
  var current = position;
  for (final uci in line.take(kMaxVariationPlies)) {
    final move = Move.parse(uci);
    if (move == null || !current.isLegal(move)) break;
    final (next, san) = current.makeSan(move);
    moves.add(SanMove(san, current.normalizeMove(move)));
    current = next;
  }
  return moves;
}

/// Finds where the middlegame and the endgame start in a game.
GamePhases divideGame(List<Position> positions) {
  final boards = positions.map((position) => position.board).toList();
  final middle = boards.indexWhere(
    (board) => _majorsAndMinors(board) <= 10 || _isBackrankSparse(board) || _mixedness(board) > 150,
  );
  if (middle < 0) return (middle: null, end: null);
  final end = boards.indexWhere((board) => _majorsAndMinors(board) <= 6);
  return (middle: end < 0 || middle < end ? middle : null, end: end < 0 ? null : end);
}

int _majorsAndMinors(Board board) => board.occupied.diff(board.kings.union(board.pawns)).size;

bool _isBackrankSparse(Board board) =>
    board.white.intersect(SquareSet.firstRank).size < 4 ||
    board.black.intersect(SquareSet.eighthRank).size < 4;

int _mixedness(Board board) {
  var score = 0;
  for (var y = 0; y < 7; y++) {
    for (var x = 0; x < 7; x++) {
      var white = 0;
      var black = 0;
      for (final square in [x + 8 * y, x + 1 + 8 * y, x + 8 * (y + 1), x + 1 + 8 * (y + 1)]) {
        if (board.white.has(Square(square))) white++;
        if (board.black.has(Square(square))) black++;
      }
      score += _regionScore(y + 1, white, black);
    }
  }
  return score;
}

int _regionScore(int y, int white, int black) => switch ((white, black)) {
  (0, 1) => 1 + y,
  (0, 2) => y < 6 ? 2 + (6 - y) : 0,
  (0, 3) || (0, 4) => y < 7 ? 3 + (7 - y) : 0,
  (1, 0) => 1 + (8 - y),
  (1, 1) => 5 + (4 - y).abs(),
  (1, 2) => 4 + (7 - y),
  (1, 3) => 5 + (7 - y),
  (2, 0) => y > 2 ? 2 + (y - 2) : 0,
  (2, 1) => 4 + (y - 1),
  (2, 2) => 7,
  (3, 0) => y > 1 ? 3 + (y - 1) : 0,
  (3, 1) => 5 + (y - 1),
  (4, 0) => y > 1 ? 3 + (y - 1) : 0,
  _ => 0,
};
