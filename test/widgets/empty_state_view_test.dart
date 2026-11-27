import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/widgets/empty_state_view.dart';

void main() {
  group('EmptyStateView', () {
    testWidgets('renders title, subtitle, and triggers optional CTA', (
      WidgetTester tester,
    ) async {
      bool tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyStateView(
              icon: Icons.menu_book_outlined,
              title: 'Nothing here',
              subtitle: 'Add something to begin',
              actionLabel: 'Add Now',
              onAction: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Nothing here'), findsOneWidget);
      expect(find.text('Add something to begin'), findsOneWidget);
      await tester.tap(find.text('Add Now'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('hides CTA button when actionLabel or onAction is null', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyStateView(
              icon: Icons.inbox_outlined,
              title: 'Empty',
              subtitle: 'No items',
            ),
          ),
        ),
      );

      expect(find.byType(FilledButton), findsNothing);
    });
  });
}
