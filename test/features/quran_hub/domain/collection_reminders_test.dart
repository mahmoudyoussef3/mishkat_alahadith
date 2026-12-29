import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/collection_reminder.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/surah_collection.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/collection_reminder_use_cases.dart';

import '../quran_hub_fakes.dart';

void main() {
  group('CollectionReminder.all', () {
    test('suggests the Friday collection every Friday at ten', () {
      final friday = CollectionReminder.all.singleWhere(
        (reminder) => reminder.collectionId == 'friday',
      );

      expect(
        (friday.weekday, friday.hour, friday.minute),
        (DateTime.friday, 10, 0),
      );
    });

    test('every reminder opens a collection that exists', () {
      final ids = {for (final c in SurahCollection.all) c.id};

      for (final reminder in CollectionReminder.all) {
        expect(ids, contains(reminder.collectionId));
      }
    });

    test('every reminder falls at a real time of day', () {
      for (final reminder in CollectionReminder.all) {
        expect(reminder.hour, inInclusiveRange(0, 23));
        expect(reminder.minute, inInclusiveRange(0, 59));
        if (reminder.weekday case final weekday?) {
          expect(weekday, inInclusiveRange(DateTime.monday, DateTime.sunday));
        }
      }
    });

    test('no collection is suggested twice', () {
      final ids = [for (final r in CollectionReminder.all) r.collectionId];

      expect(ids.toSet(), hasLength(ids.length));
    });
  });

  group('SyncCollectionRemindersUseCase', () {
    test('schedules every reminder while they are on', () async {
      final repo = FakeCollectionReminderRepo(enabled: true);

      await SyncCollectionRemindersUseCase(repo)();

      expect(repo.scheduled, [CollectionReminder.all]);
      expect(repo.cancels, 0);
    });

    test('clears the reminders while they are off', () async {
      final repo = FakeCollectionReminderRepo();

      await SyncCollectionRemindersUseCase(repo)();

      expect(repo.scheduled, isEmpty);
      expect(repo.cancels, 1);
    });

    test('leaves the reminders alone when the choice cannot be read', () async {
      final repo = FakeCollectionReminderRepo(failEnabledRead: true);

      final result = await SyncCollectionRemindersUseCase(repo)();

      expect(result, isA<ApiFailure<void>>());
      expect(repo.scheduled, isEmpty);
      expect(repo.cancels, 0);
    });
  });

  group('SetCollectionRemindersEnabledUseCase', () {
    SetCollectionRemindersEnabledUseCase useCaseFor(
      FakeCollectionReminderRepo repo,
    ) => SetCollectionRemindersEnabledUseCase(
      repo,
      SyncCollectionRemindersUseCase(repo),
    );

    test('turning them on schedules them at once', () async {
      final repo = FakeCollectionReminderRepo();

      final result = await useCaseFor(repo)(true);

      expect(result, isA<ApiSuccess<void>>());
      expect(repo.enabled, isTrue);
      expect(repo.scheduled, hasLength(1));
    });

    test('turning them off clears them', () async {
      final repo = FakeCollectionReminderRepo(enabled: true);

      await useCaseFor(repo)(false);

      expect(repo.enabled, isFalse);
      expect(repo.cancels, 1);
    });

    test('a refused permission schedules nothing', () async {
      final repo = FakeCollectionReminderRepo(permissionGranted: false);

      final result = await useCaseFor(repo)(true);

      expect((result as ApiFailure).failure.message, 'permission');
      expect(repo.scheduled, isEmpty);
    });
  });
}
