import 'package:chessground/chessground.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_mixin.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/view/engine/engine_button.dart';
import 'package:material_ui/material_ui.dart';

import 'test_engine_app.dart';

void main() {
  testWidgets('Engine starts immediately after the request eval delay', (tester) async {
    // loads a finished game, disable cloud eval because it is usually not available in mid/end game
    await makeEngineTestApp(tester, isCloudEvalEnabled: false, gameId: const GameId('xze7RH66'));

    expect(find.byType(CircularProgressIndicator), findsOne);
    // wait for the game to be loaded
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(Chessboard), findsOne);

    // engine not yet started, so there is no evaluation
    expect(engineDepth(tester), isNull);

    // wait for engine
    await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);
    expect(engineDepth(tester), 16);
  });

  testWidgets('A tap on the engine button turns the live engine off, and on again', (tester) async {
    await makeEngineTestApp(tester, isCloudEvalEnabled: false, gameId: const GameId('xze7RH66'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);
    expect(engineDepth(tester), 16);

    await tester.tap(find.byType(EngineButton));
    await tester.pump(const Duration(milliseconds: 500));
    final container = ProviderScope.containerOf(tester.element(find.byType(EngineButton)));
    expect(container.read(engineEvaluationPreferencesProvider).isEnabled, isFalse);

    await tester.tap(find.byType(EngineButton));
    await tester.pump(const Duration(milliseconds: 500));
    expect(container.read(engineEvaluationPreferencesProvider).isEnabled, isTrue);
    await tester.pump(kRequestEvalDebounceDelay + kEngineEvalEmissionThrottleDelay);
    expect(engineDepth(tester), 16);
  });
}
