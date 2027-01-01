import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/service/local_analysis_service.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:logging/logging.dart';

final _logger = Logger('BackgroundAnalysisService');

/// A provider for [BackgroundAnalysisService].
final backgroundAnalysisServiceProvider = Provider<BackgroundAnalysisService>((Ref ref) {
  final service = BackgroundAnalysisService(ref);
  ref.onDispose(service.dispose);
  return service;
}, name: 'BackgroundAnalysisServiceProvider');

/// Lets the analysis of a game go on after the app leaves the foreground.
///
/// iOS stops an app soon after it leaves the foreground. The native side (`BackgroundAnalysis` in
/// `AppDelegate.swift`) asks the system for more time while [LocalAnalysisService] works: about half
/// a minute on every version of iOS, and from iOS 26 until the analysis is done, with its progress
/// on the Lock Screen.
class BackgroundAnalysisService(final Ref _ref) {
  @visibleForTesting
  static const channel = MethodChannel('chessdotstock/background_analysis');

  bool _isActive = false;
  AppLifecycleListener? _lifecycleListener;

  /// Starts to follow the analyses of [LocalAnalysisService].
  void start() {
    _ref.listen(localAnalysisServiceProvider, (_, next) => _onState(next), fireImmediately: true);
    // The system can end what it gave while the app was in the background: ask again.
    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        if (_isActive) _send('start', _ref.read(localAnalysisServiceProvider));
      },
    );
  }

  void dispose() {
    _lifecycleListener?.dispose();
    if (_isActive) _invoke('stop', const {'success': false});
  }

  void _onState(LocalAnalysisState state) {
    if (state.isActive) {
      _send(_isActive ? 'update' : 'start', state);
      _isActive = true;
    } else if (_isActive) {
      _isActive = false;
      _invoke('stop', const {'success': true});
    }
  }

  void _send(String method, LocalAnalysisState state) {
    final context = appNavigatorKey.currentContext;
    final l10n = context != null && context.mounted
        ? context.l10n
        : lookupAppLocalizations(const Locale('en'));
    final running = state.running;
    final total = state.total < 1 ? 1 : state.total;
    final fraction = ((state.current - 1 + (running?.fraction ?? 0)) / total).clamp(0.0, 1.0);
    _invoke(method, {
      // One line is enough: the system shows the icon of the app next to it.
      'title': total > 1 || running == null || running.total == 0
          ? l10n.appAnalyzingGame('${state.current.clamp(1, total)}', '$total')
          : l10n.appAnalyzingPosition('${running.done}', '${running.total}'),
      'subtitle': '',
      'fraction': fraction,
    });
  }

  /// The analysis does not depend on the answer: without the native side, it only stops when the
  /// app does.
  Future<void> _invoke(String method, Map<String, Object> arguments) async {
    try {
      await channel.invokeMethod<void>(method, arguments);
    } catch (e) {
      _logger.fine('Could not call $method: $e');
    }
  }
}
