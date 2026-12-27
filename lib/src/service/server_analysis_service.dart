import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/uci.dart';
import 'package:lichess_mobile/src/model/game/server_eval_event.dart';

part 'server_analysis_service.freezed.dart';

@freezed
sealed class const ServerAnalysisSource._() with _$ServerAnalysisSource {
  const factory({required GameId gameId}) = _ServerAnalysisSource;
}

/// A provider for [ServerAnalysisService].
final serverAnalysisServiceProvider = Provider<ServerAnalysisService>(
  (Ref ref) => ServerAnalysisService(),
  name: 'ServerAnalysisServiceProvider',
);

class ServerAnalysisService() {
  final _currentAnalysis = ValueNotifier<ServerAnalysisSource?>(null);

  final _analysisProgress = ValueNotifier<(ServerAnalysisSource, ServerEvalEvent)?>(null);

  /// The current game being analyzed.
  ValueListenable<ServerAnalysisSource?> get currentAnalysis => _currentAnalysis;

  /// The last analysis progress event received from the server.
  ValueListenable<(ServerAnalysisSource, ServerEvalEvent)?> get lastAnalysisEvent =>
      _analysisProgress;

  /// Launches the analysis of a game that is only on this device: see `LocalAnalysisService`.
  void Function(GameId gameId)? localAnalyser;

  /// Tells that the game [gameId] is being analysed on this device.
  void beginLocalAnalysis(GameId gameId) {
    _currentAnalysis.value = ServerAnalysisSource(gameId: gameId);
  }

  /// Publishes what is known so far about the game [gameId].
  void publishLocalAnalysis(GameId gameId, ServerEvalEvent event) {
    _analysisProgress.value = (ServerAnalysisSource(gameId: gameId), event);
  }

  /// Tells that the game [gameId] is not being analysed any more.
  void endLocalAnalysis(GameId gameId) {
    if (_currentAnalysis.value == ServerAnalysisSource(gameId: gameId)) {
      _currentAnalysis.value = null;
    }
  }

  /// Requests the analysis of a game.
  ///
  /// The game is analysed on this device: this only launches the analysis.
  Future<void> requestAnalysis(ServerAnalysisSource source) async {
    localAnalyser?.call(source.gameId);
  }

  /// Merge the ongoing analysis from the server into the given node tree.
  static void mergeOngoingAnalysis(Node n1, Map<String, dynamic> n2) {
    final eval = n2['eval'] as Map<String, dynamic>?;
    final cp = eval?['cp'] as int?;
    final mate = eval?['mate'] as int?;
    final pgnEval = cp != null
        ? PgnEvaluation.pawns(pawns: cpToPawns(cp))
        : mate != null
        ? PgnEvaluation.mate(mate: mate)
        : null;
    final glyphs = n2['glyphs'] as List<dynamic>?;
    final glyph = glyphs?.first as Map<String, dynamic>?;
    final comments = n2['comments'] as List<dynamic>?;
    final comment = (comments?.first as Map<String, dynamic>?)?['text'] as String?;
    final children = n2['children'] as List<dynamic>? ?? [];
    final pgnComment = pgnEval != null ? PgnComment(eval: pgnEval, text: comment) : null;
    if (n1 is Branch) {
      if (pgnComment != null) {
        if (n1.lichessAnalysisComments == null) {
          n1.lichessAnalysisComments = [pgnComment];
        } else {
          n1.lichessAnalysisComments!.removeWhere((c) => c.eval != null);
          n1.lichessAnalysisComments!.add(pgnComment);
        }
      }
      if (glyph != null) {
        n1.nags ??= [glyph['id'] as int];
      }
    }
    for (final c in children) {
      final n2child = c as Map<String, dynamic>;
      final uci = n2child['uci'] as String;
      final n1child = n1.childById(UciCharPair.fromUci(uci));
      if (n1child != null) {
        mergeOngoingAnalysis(n1child, n2child);
      } else {
        final san = n2child['san'] as String;
        final move = Move.parse(uci)!;
        final branch = Branch(
          position: n1.position.playUnchecked(move),
          sanMove: SanMove(san, move),
          isCollapsed: children.length > 1,
        );
        n1.addChild(branch);
        // Lichess leaves the rest of the line to its next events, but there may be no other.
        mergeOngoingAnalysis(branch, n2child);
      }
    }
  }
}

/// A provider that exposes the current game being analyzed by the server.
final currentAnalysisProvider =
    NotifierProvider.autoDispose<CurrentAnalysis, ServerAnalysisSource?>(
      CurrentAnalysis.new,
      name: 'CurrentAnalysisProvider',
    );

class CurrentAnalysis() extends Notifier<ServerAnalysisSource?> {
  @override
  ServerAnalysisSource? build() {
    final listenable = ref.watch(serverAnalysisServiceProvider).currentAnalysis;

    listenable.addListener(_listener);

    ref.onDispose(() {
      listenable.removeListener(_listener);
    });

    return listenable.value;
  }

  void _listener() {
    final source = ref.read(serverAnalysisServiceProvider).currentAnalysis.value;
    if (state != source) {
      state = source;
    }
  }
}
