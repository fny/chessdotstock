import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/ui_events.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';

final uiEventCoordinatorProvider = Provider<UiEventCoordinator>((Ref ref) {
  final coordinator = UiEventCoordinator(ref);
  ref.onDispose(coordinator.dispose);
  return coordinator;
}, name: 'UiEventCoordinatorProvider');

/// Listens to the [uiEventBusProvider] and react to UI events the model layer asks for.
class UiEventCoordinator(final Ref ref) {
  StreamSubscription<UiEvent>? _subscription;

  void start() {
    _subscription = ref.read(uiEventBusProvider).stream.listen(_handle);
  }

  void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }

  void _handle(UiEvent event) {
    switch (event) {
      case ShowErrorEvent(:final message):
        final context = _currentContext;
        if (context != null) {
          showSnackBar(context, message(context.l10n), type: SnackBarType.error);
        }
    }
  }

  /// The context of the navigator of the app, or `null` when there is no
  /// widget tree to show anything in.
  BuildContext? get _currentContext {
    final context = appNavigatorKey.currentContext;
    return context != null && context.mounted ? context : null;
  }
}
