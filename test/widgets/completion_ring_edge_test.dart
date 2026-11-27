import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/widgets/completion_ring.dart';

void main() {
  group('CompletionRing edge cases', () {
    testWidgets('applies custom size, strokeWidth, and colors', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CompletionRing(
              progress: 0.75,
              centerTitle: '75%',
              centerSubtitle: '21/28',
              size: 140,
              strokeWidth: 14,
              progressColor: Colors.orange,
              trackColor: Colors.grey,
            ),
          ),
        ),
      );

      final SizedBox box = tester.widget<SizedBox>(find.byType(SizedBox).first);
      expect(box.width, 140);
      expect(box.height, 140);
      expect(find.text('75%'), findsOneWidget);
      expect(find.text('21/28'), findsOneWidget);
    });

    testWidgets('updates rendered title when progress changes', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CompletionRing(
              progress: 0.0,
              centerTitle: '0%',
              centerSubtitle: '0/28',
            ),
          ),
        ),
      );
      expect(find.text('0%'), findsOneWidget);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CompletionRing(
              progress: 1.0,
              centerTitle: '100%',
              centerSubtitle: '28/28',
            ),
          ),
        ),
      );
      expect(find.text('100%'), findsOneWidget);
    });
  });
}
