import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/widgets/confirm_dialog.dart';

void main() {
  group('showConfirmDialog', () {
    testWidgets('returns true on confirm and false on cancel', (
      WidgetTester tester,
    ) async {
      bool? lastResult;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (BuildContext context) {
              return Scaffold(
                body: Center(
                  child: FilledButton(
                    onPressed: () async {
                      lastResult = await showConfirmDialog(
                        context,
                        title: 'Delete Item',
                        message: 'Are you sure?',
                        confirmLabel: 'Delete',
                        isDestructive: true,
                      );
                    },
                    child: const Text('Open'),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Delete Item'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump();
      expect(lastResult, isFalse);

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump();
      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump();
      expect(lastResult, isTrue);
    });
  });
}
