import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/widgets/board.dart';
import 'package:material_ui/material_ui.dart';

import '../test_provider_scope.dart';

void main() {
  group('iOS back swipe', () {
    Future<void> pushBoardScreen(
      WidgetTester tester,
      PlayerSide playerSide, {
      double sideMargin = 0,
    }) async {
      final controller = ChessboardController(
        game: buildGameData(
          fen: Chess.initial.fen,
          variant: Variant.standard,
          position: Chess.initial,
          playerSide: playerSide,
          boardHighlights: true,
        ),
      );
      addTearDown(controller.dispose);
      final app = await makeTestProviderScope(
        tester,
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                buildScreenRoute<void>(
                  screen: Scaffold(
                    body: Padding(
                      padding: EdgeInsets.symmetric(horizontal: sideMargin),
                      child: Center(
                        child: LayoutBuilder(
                          builder: (context, constraints) => BoardWidget(
                            size: constraints.maxWidth,
                            orientation: Side.white,
                            settings: const ChessboardSettings(),
                            controller: controller,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.pumpWidget(app);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(Chessboard), findsOneWidget);
    }

    testWidgets('does not pop the screen when the drag starts on an interactive board', (
      tester,
    ) async {
      await pushBoardScreen(tester, PlayerSide.white);

      final boardRect = tester.getRect(find.byType(Chessboard));
      await tester.dragFrom(Offset(boardRect.left + 5, boardRect.center.dy), const Offset(300, 0));
      await tester.pumpAndSettle();

      expect(find.byType(Chessboard), findsOneWidget);
    }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

    testWidgets('pops the screen when the drag starts on a non-interactive board', (tester) async {
      await pushBoardScreen(tester, PlayerSide.none);

      final boardRect = tester.getRect(find.byType(Chessboard));
      await tester.dragFrom(Offset(boardRect.left + 5, boardRect.center.dy), const Offset(300, 0));
      await tester.pumpAndSettle();

      expect(find.byType(Chessboard), findsNothing);
    }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

    testWidgets('pops the screen when the drag starts outside of the board', (tester) async {
      await pushBoardScreen(tester, PlayerSide.white);

      final boardRect = tester.getRect(find.byType(Chessboard));
      await tester.dragFrom(Offset(5, boardRect.top - 20), const Offset(300, 0));
      await tester.pumpAndSettle();

      expect(find.byType(Chessboard), findsNothing);
    }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

    testWidgets('does not pop the screen when the drag starts beside an interactive board', (
      tester,
    ) async {
      await pushBoardScreen(tester, PlayerSide.white, sideMargin: 12);

      final boardRect = tester.getRect(find.byType(Chessboard));
      expect(boardRect.left, greaterThanOrEqualTo(12));
      await tester.dragFrom(Offset(5, boardRect.center.dy), const Offset(300, 0));
      await tester.pumpAndSettle();

      expect(find.byType(Chessboard), findsOneWidget);
    }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

    testWidgets('pops the screen when the drag starts beside a non-interactive board', (
      tester,
    ) async {
      await pushBoardScreen(tester, PlayerSide.none, sideMargin: 12);

      final boardRect = tester.getRect(find.byType(Chessboard));
      await tester.dragFrom(Offset(5, boardRect.center.dy), const Offset(300, 0));
      await tester.pumpAndSettle();

      expect(find.byType(Chessboard), findsNothing);
    }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

    testWidgets('pops the screen when the drag starts beside an inset board, above it', (
      tester,
    ) async {
      await pushBoardScreen(tester, PlayerSide.white, sideMargin: 12);

      final boardRect = tester.getRect(find.byType(Chessboard));
      await tester.dragFrom(Offset(5, boardRect.top - 20), const Offset(300, 0));
      await tester.pumpAndSettle();

      expect(find.byType(Chessboard), findsNothing);
    }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));
  });
}
