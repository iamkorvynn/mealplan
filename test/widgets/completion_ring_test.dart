import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/widgets/completion_ring.dart';

void main() {
  group('CompletionRing', () {
    testWidgets('renders center title and subtitle', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CompletionRing(
              progress: 0.5,
              centerTitle: '50%',
              centerSubtitle: '14/28 slots',
            ),
          ),
        ),
      );

      expect(find.text('50%'), findsOneWidget);
      expect(find.text('14/28 slots'), findsOneWidget);
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
    });

    testWidgets('clamps out-of-range progress values without throwing', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: <Widget>[
                CompletionRing(
                  progress: -0.4,
                  centerTitle: '0%',
                  centerSubtitle: '0/28',
                ),
                CompletionRing(
                  progress: 1.8,
                  centerTitle: '100%',
                  centerSubtitle: '28/28',
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('0%'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
    });
  });
}
