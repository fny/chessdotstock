import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_avatar.dart';
import 'package:material_ui/material_ui.dart';

/// The round picture of a chess.com player.
class const PlayerAvatar({required final String username, required final double size, super.key})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placeholder = Icon(Icons.account_circle, size: size);
    return ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: switch (ref.watch(chessComAvatarProvider(username)).value) {
          final data? => Image.memory(
            data,
            fit: .cover,
            gaplessPlayback: true,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => placeholder,
          ),
          null => placeholder,
        },
      ),
    );
  }
}
