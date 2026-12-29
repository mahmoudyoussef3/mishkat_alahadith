import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/domain/entities/explained_hadith.dart';
import 'package:mishkat_almasabih/core/helpers/epoch_day.dart';
import 'package:mishkat_almasabih/core/notification/daily_hadith_payload.dart';
import 'package:mishkat_almasabih/features/hadith_daily/data/mappers/daily_hadith_mappers.dart';
import 'package:mishkat_almasabih/features/hadith_daily/data/models/daily_hadith_day_model.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/entities/daily_hadith.dart';

void main() {
  final day = DateTime(2026, 12, 1);
  const full = ExplainedHadith(
    id: '7',
    hadeeth: ' إنما الأعمال بالنيات ',
    attribution: 'متفق عليه',
    grade: 'صحيح',
    wordsMeanings: [HadithWordMeaning(word: 'النيات', meaning: 'المقاصد')],
  );

  test('a planned day survives being saved as JSON and read back', () {
    final model = DailyHadith(day: day, hadith: full).toModel();

    final back =
        DailyHadithDayModel.fromJson(
          jsonDecode(jsonEncode(model.toJson())) as Map<String, dynamic>,
        ).toEntity();

    expect(back.day, day);
    expect(back.hadith.id, '7');
    expect(back.hadith.wordsMeanings?.single.meaning, 'المقاصد');
  });

  test("a reminder carries the hadith's text, source and day", () {
    final fireAt = DateTime(2026, 12, 1, 9);

    final notification =
        (
          fireAt: fireAt,
          dailyHadith: DailyHadith(day: day, hadith: full),
        ).toNotification();

    expect(notification.title, 'حديث اليوم');
    expect(notification.body, 'إنما الأعمال بالنيات');
    expect(notification.subtitle, 'متفق عليه · صحيح');
    expect(notification.fireAt, fireAt);
    expect(
      DailyHadithPayload.tryParse(notification.payload)?.epochDay,
      epochDayOf(day),
    );
  });

  test('a reminder without a source has no subtitle', () {
    final notification =
        (
          fireAt: day,
          dailyHadith: DailyHadith(
            day: day,
            hadith: const ExplainedHadith(hadeeth: 'نص'),
          ),
        ).toNotification();

    expect(notification.subtitle, isNull);
  });

  test('each day has its own reminder id', () {
    int idOn(DateTime d) =>
        (
          fireAt: d,
          dailyHadith: DailyHadith(day: d, hadith: full),
        ).toNotification().id;

    expect(idOn(day), isNot(idOn(DateTime(2026, 12, 2))));
  });
}
