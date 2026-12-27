import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/service/sound_service.dart';

/// A provider for [MoveFeedbackService].
final moveFeedbackServiceProvider = Provider<MoveFeedbackService>((ref) {
  return MoveFeedbackService(ref.watch(soundServiceProvider), ref);
}, name: 'MoveFeedbackServiceProvider');

/// Plays move sounds and gives haptic feedback for played and selected moves.
class MoveFeedbackService(final SoundService _sound, final Ref _ref) {
  void playedMove(SanMove move) {
    _moveSound(move);
    if (!_ref.read(boardPreferencesProvider).hapticFeedback) return;
    if (move.isCheck || move.isCheckmate) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  /// Replaying or watching moves gives sound only. The initial position has no move.
  void replayedMove(SanMove? move) {
    if (move != null) _moveSound(move);
  }

  void _moveSound(SanMove move) {
    if (move.isCapture) {
      _sound.play(.capture);
    } else {
      _sound.play(.move);
    }
  }
}
