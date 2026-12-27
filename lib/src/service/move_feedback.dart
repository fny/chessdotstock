import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';

/// A provider for [MoveFeedbackService].
final moveFeedbackServiceProvider = Provider<MoveFeedbackService>((ref) {
  return MoveFeedbackService(ref);
}, name: 'MoveFeedbackServiceProvider');

/// Gives haptic feedback for the moves that are played on the board.
class MoveFeedbackService(final Ref _ref) {
  void playedMove(SanMove move) {
    if (!_ref.read(boardPreferencesProvider).hapticFeedback) return;
    if (move.isCheck || move.isCheckmate) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }
}
