import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('NoOpReminderScheduler', () {
    test('records reminder sync calls and cancellations', () async {
      final NoOpReminderScheduler scheduler = NoOpReminderScheduler();
      await scheduler.initialize();
      await scheduler.syncDailyReminder(
        enabled: true,
        hour: 17,
        minute: 30,
      );
      expect(scheduler.lastEnabled, isTrue);
      expect(scheduler.lastHour, 17);
      expect(scheduler.lastMinute, 30);
      expect(scheduler.cancelCount, 0);

      await scheduler.syncDailyReminder(
        enabled: false,
        hour: 17,
        minute: 30,
      );
      expect(scheduler.lastEnabled, isFalse);
      expect(scheduler.cancelCount, 1);

      await scheduler.cancelAll();
      expect(scheduler.cancelCount, 2);
    });
  });

  group('NotificationService', () {
    test('handles headless test environment gracefully without throwing', () async {
      final NotificationService service = NotificationService();
      await service.initialize();
      await service.syncDailyReminder(enabled: false, hour: 18, minute: 0);
      await service.cancelAll();
    });
  });
}
