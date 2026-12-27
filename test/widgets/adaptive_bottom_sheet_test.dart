import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:material_ui/material_ui.dart';

import '../test_helpers.dart';
import '../test_provider_scope.dart';

void main() {
  testWidgets('shows an opaque sheet by default', variant: kPlatformVariant, (tester) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () => showAdaptiveBottomSheet<void>(
                context: context,
                builder: (_) => const BottomSheetScrollableContainer(
                  children: [
                    ListSection(
                      children: [
                        ListTile(title: Text('Row')),
                        SwitchSettingTile(title: Text('Switch'), value: true),
                      ],
                    ),
                  ],
                ),
              ),
              child: const Text('Show'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(app);
    await tester.tap(find.text('Show'));
    await tester.pumpAndSettle();

    final isIOS = debugDefaultTargetPlatformOverride == TargetPlatform.iOS;
    expect(find.text('Row'), findsOneWidget);
    expect(find.byType(OpaqueBottomSheetFrame), isIOS ? findsOneWidget : findsNothing);
    if (isIOS) {
      // The short content opens at the shared minimum height.
      final screenHeight = tester.view.physicalSize.height / tester.view.devicePixelRatio;
      expect(
        tester.getSize(find.byType(OpaqueBottomSheetFrame)).height,
        moreOrLessEquals(screenHeight * kBottomSheetMinHeightFraction),
      );
      final frameMaterial = tester.widget<Material>(
        find
            .descendant(of: find.byType(OpaqueBottomSheetFrame), matching: find.byType(Material))
            .first,
      );
      expect(frameMaterial.color!.a, 1.0);
    }

    // The section card is opaque.
    final cardMaterial = tester.widget<Material>(
      find.descendant(of: find.byType(ListSection), matching: find.byType(Material)).first,
    );
    expect(cardMaterial.color!.a, 1.0);
  });
}
