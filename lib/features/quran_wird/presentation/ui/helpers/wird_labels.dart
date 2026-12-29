import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';

import '../../../domain/entities/wird_insights.dart';

/// The words the wird's screens use, kept in one place so the home card and
/// the insights screen always say the same thing.
abstract final class WirdLabels {
  /// «٤ / ١٥»: how far toward a goal.
  static String ratio(int done, int goal) => toArabicDigits('$done / $goal');

  /// «٣ أيام»; «ابدأ سلسلتك» before the first.
  static String streak(int days) =>
      days == 0 ? 'ابدأ سلسلتك' : arabicCount(days, ArabicNoun.day);

  /// The noun that follows a count of days: «يوم», «يومان», «أيام», «يوماً».
  static String dayUnit(int days) =>
      arabicCount(days, ArabicNoun.day).replaceFirst(RegExp(r'^[٠-٩]+ '), '');

  /// What to tell the reader about today.
  static String headline(WirdDayProgress today) => switch (today.status) {
    WirdDayStatus.complete => 'ما شاء الله، أتممت وردك اليوم',
    WirdDayStatus.kept => 'أحسنت! بقي هدف واحد لإتمام وردك',
    WirdDayStatus.started => 'بداية موفقة، واصل حتى تبلغ هدفك',
    WirdDayStatus.none => 'ابدأ وردك اليوم بالقراءة أو الاستماع',
  };

  /// What is left of today's goals, or null once both are met.
  static String? remaining(WirdDayProgress today) {
    final parts = [
      if (!today.listeningMet)
        'استماع ${toArabicDigits('${((today.goals.listeningSeconds - today.listenedSeconds) / 60).ceil()}')} د',
      if (!today.readingMet)
        'قراءة ${arabicCount(today.goals.readingPages - today.pagesRead, ArabicNoun.page)}',
    ];
    return parts.isEmpty ? null : 'المتبقي: ${parts.join(' · ')}';
  }
}
