import 'package:mishkat_almasabih/core/data/mappers/explained_hadith_mapper.dart';
import 'package:mishkat_almasabih/core/data/models/new_daily_hadith_model.dart';
import 'package:mishkat_almasabih/core/domain/entities/explained_hadith.dart';
import 'package:mishkat_almasabih/core/helpers/epoch_day.dart';
import 'package:mishkat_almasabih/core/notification/daily_hadith_payload.dart';

import '../../domain/entities/daily_hadith.dart';
import '../models/daily_hadith_day_model.dart';
import '../models/daily_hadith_notification.dart';

extension DailyHadithDayModelMapper on DailyHadithDayModel {
  DailyHadith toEntity() =>
      DailyHadith(day: dayOfEpochDay(day), hadith: hadith.toEntity());
}

extension DailyHadithMapper on DailyHadith {
  DailyHadithDayModel toModel() => DailyHadithDayModel(
    day: epochDayOf(day),
    hadith: hadith.toDailyHadithModel(),
  );
}

extension ExplainedHadithDailyModelMapper on ExplainedHadith {
  /// The shape the day's hadith is saved in, for Home and the widget.
  NewDailyHadithModel toDailyHadithModel() => NewDailyHadithModel(
    id: id,
    title: title,
    hadeeth: hadeeth,
    attribution: attribution,
    grade: grade,
    explanation: explanation,
    hints: hints,
    categories: categories,
    words_meanings:
        wordsMeanings
            ?.map(
              (w) => DailyHadithWordMeaning(word: w.word, meaning: w.meaning),
            )
            .toList(),
  );
}

extension DailyHadithReminderMapper on DailyHadithReminder {
  /// Clear of the ids other notifications use: daily ayahs from 700000000 by
  /// day, prayer reminders by date in the low hundreds of millions, pushes by
  /// the second they arrive, in the billions.
  static const int _idBase = 710000000;

  DailyHadithNotification toNotification() {
    final epochDay = epochDayOf(dailyHadith.day);
    final hadith = dailyHadith.hadith;
    final source = [
      hadith.attribution,
      hadith.grade,
    ].where((part) => part != null && part.trim().isNotEmpty).join(' · ');
    return DailyHadithNotification(
      // One id per day, so rescheduling a day replaces it.
      id: _idBase + epochDay,
      title: 'حديث اليوم',
      body: hadith.hadeeth?.trim() ?? '',
      subtitle: source.isEmpty ? null : source,
      payload: DailyHadithPayload(epochDay).encode(),
      fireAt: fireAt,
    );
  }
}
