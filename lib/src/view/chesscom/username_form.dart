import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_repository.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:material_ui/material_ui.dart';

/// A field for a chess.com username, which checks that there is such a player.
class const UsernameForm({
  required final String label,
  required final String buttonLabel,

  /// Called with the name of a player who exists, or who could not be looked up.
  required final void Function(String username) onFound,
  super.key,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<UsernameForm> createState() => _UsernameFormState();
}

class _UsernameFormState() extends ConsumerState<UsernameForm> {
  final _controller = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final username = _controller.text.trim();
    if (_isLoading || username.isEmpty) return;
    if (!RegExp(r'^[\w-]+$').hasMatch(username)) {
      setState(() => _error = context.l10n.appUsernameRules);
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await ref.read(chessComRepositoryProvider).getMonths(username);
    } on ChessComPlayerNotFound catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = context.l10n.appPlayerNotFound(e.username);
        });
      }
      return;
    } catch (_) {
      // Chess.com is out of reach. The next screen has the games of a previous visit, or says so.
    }
    if (mounted) widget.onFound(username);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      spacing: 12.0,
      children: [
        TextField(
          key: const ValueKey('chesscom-username'),
          controller: _controller,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: .go,
          enabled: !_isLoading,
          decoration: InputDecoration(
            labelText: widget.label,
            border: const OutlineInputBorder(),
            errorText: _error,
            errorMaxLines: 2,
          ),
          onSubmitted: (_) => _submit(),
        ),
        FilledButton(
          onPressed: _isLoading ? null : _submit,
          child: _isLoading
              ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator.adaptive())
              : Text(widget.buttonLabel),
        ),
      ],
    );
  }
}
