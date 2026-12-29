import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_goals.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_insights.dart';
import 'package:mishkat_almasabih/features/quran_wird/presentation/ui/helpers/wird_labels.dart';

WirdDayProgress _today({int seconds = 0, int pages = 0}) => WirdDayProgress(
  date: DateTime(2026, 12, 1),
  listenedSeconds: seconds,
  pagesRead: pages,
  goals: const WirdGoals(listeningMinutes: 10, readingPages: 3),
);

void main() {
  test('names a count of days in the form the number needs', () {
    expect(WirdLabels.dayUnit(0), 'يوم');
    expect(WirdLabels.dayUnit(1), 'يوم');
    expect(WirdLabels.dayUnit(2), 'يومان');
    expect(WirdLabels.dayUnit(5), 'أيام');
    expect(WirdLabels.dayUnit(15), 'يوماً');
  });

  test('invites the reader to start a streak', () {
    expect(WirdLabels.streak(0), 'ابدأ سلسلتك');
    expect(WirdLabels.streak(3), '٣ أيام');
  });

  test('writes progress with Arabic-Indic digits', () {
    expect(WirdLabels.ratio(4, 15), '٤ / ١٥');
  });

  group('remaining', () {
    test('lists both goals when neither is met', () {
      expect(
        WirdLabels.remaining(_today(seconds: 90)),
        'المتبقي: استماع ٩ د · قراءة ٣ صفحات',
      );
    });

    test('rounds the minutes left up, so it never reads zero too early', () {
      expect(
        WirdLabels.remaining(_today(seconds: 599, pages: 3)),
        'المتبقي: استماع ١ د',
      );
    });

    test('lists only what is left', () {
      expect(
        WirdLabels.remaining(_today(seconds: 600, pages: 1)),
        'المتبقي: قراءة صفحتان',
      );
    });

    test('is null once both are met', () {
      expect(WirdLabels.remaining(_today(seconds: 600, pages: 3)), isNull);
    });
  });

  test('says something for each state of the day', () {
    expect(WirdLabels.headline(_today()), contains('ابدأ'));
    expect(WirdLabels.headline(_today(seconds: 5)), contains('بداية'));
    expect(WirdLabels.headline(_today(seconds: 600)), contains('هدف واحد'));
    expect(
      WirdLabels.headline(_today(seconds: 600, pages: 3)),
      contains('أتممت'),
    );
  });
}
