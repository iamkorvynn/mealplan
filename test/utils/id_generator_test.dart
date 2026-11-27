import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/utils/id_generator.dart';

void main() {
  group('IdGenerator', () {
    test('generates unique prefixed IDs across rapid consecutive calls', () {
      final Set<String> generated = <String>{};
      for (int i = 0; i < 200; i++) {
        final String id = IdGenerator.next('rec');
        expect(id.startsWith('rec_'), isTrue);
        generated.add(id);
      }
      expect(generated.length, 200);
    });
  });
}
