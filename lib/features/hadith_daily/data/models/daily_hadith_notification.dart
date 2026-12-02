/// One day's "حديث اليوم" notification, ready to schedule.
class DailyHadithNotification {
  final int id;
  final String title;
  final String body;

  /// Who narrated or recorded the hadith, shown next to the title.
  final String? subtitle;
  final String payload;
  final DateTime fireAt;

  const DailyHadithNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.subtitle,
    required this.payload,
    required this.fireAt,
  });
}
