import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/service/background_analysis_service.dart';
import 'package:lichess_mobile/src/service/local_analysis_service.dart';

class _FakeLocalAnalysisService() extends LocalAnalysisService {
  // ignore: use_setters_to_change_properties
  void emit(LocalAnalysisState next) => state = next;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<MethodCall> calls;
  late ProviderContainer container;
  late _FakeLocalAnalysisService analyses;

  setUp(() {
    calls = [];
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(BackgroundAnalysisService.channel, (call) async {
      calls.add(call);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(BackgroundAnalysisService.channel, null));
    container = ProviderContainer(
      overrides: [localAnalysisServiceProvider.overrideWith(_FakeLocalAnalysisService.new)],
    );
    addTearDown(container.dispose);
    analyses = container.read(localAnalysisServiceProvider.notifier) as _FakeLocalAnalysisService;
    container.read(backgroundAnalysisServiceProvider).start();
  });

  const id = GameId('abcdefgh');
  Map<Object?, Object?> arguments(MethodCall call) => call.arguments as Map<Object?, Object?>;

  test('asks for time in the background while an analysis runs', () async {
    expect(calls, isEmpty);

    analyses.emit(const LocalAnalysisState(running: LocalAnalysisProgress(gameId: id), total: 1));
    analyses.emit(
      const LocalAnalysisState(
        running: LocalAnalysisProgress(gameId: id, done: 20, total: 80),
        total: 1,
      ),
    );
    analyses.emit(const LocalAnalysisState());
    await pumpEventQueue();

    expect([for (final call in calls) call.method], ['start', 'update', 'stop']);
    expect(arguments(calls[0]), {
      'title': 'Game Analysis',
      'subtitle': 'Analyzing game 1 of 1',
      'fraction': 0.0,
    });
    expect(arguments(calls[1]), {
      'title': 'Game Analysis',
      'subtitle': 'Analyzing position 20 of 80',
      'fraction': 0.25,
    });
    expect(arguments(calls[2]), {'success': true});
  });

  test('shows the progress of all the games of the queue', () async {
    // The first of four games is done, and half of the second.
    analyses.emit(
      LocalAnalysisState(
        queue: const [GameId('bbbbbbbb'), GameId('cccccccc')].lock,
        running: const LocalAnalysisProgress(gameId: id, done: 30, total: 60),
        total: 4,
      ),
    );
    await pumpEventQueue();

    expect(arguments(calls.single), {
      'title': 'Game Analysis',
      'subtitle': 'Analyzing game 2 of 4',
      'fraction': 0.375,
    });
  });

  test('asks again when the app comes back to the foreground', () async {
    void comeBack() {
      for (final state in <AppLifecycleState>[.inactive, .hidden, .paused, .hidden, .inactive]) {
        TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(state);
      }
      TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(.resumed);
    }

    comeBack();
    await pumpEventQueue();
    expect(calls, isEmpty);

    analyses.emit(const LocalAnalysisState(running: LocalAnalysisProgress(gameId: id), total: 1));
    comeBack();
    await pumpEventQueue();
    expect([for (final call in calls) call.method], ['start', 'start']);
  });

  test('works without the native side', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      BackgroundAnalysisService.channel,
      null,
    );
    analyses.emit(const LocalAnalysisState(running: LocalAnalysisProgress(gameId: id), total: 1));
    analyses.emit(const LocalAnalysisState());
    await pumpEventQueue();
    // Nothing is thrown.
    expect(calls, isEmpty);
  });
}
