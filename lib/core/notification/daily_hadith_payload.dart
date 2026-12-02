/// Where a tap on a "حديث اليوم" notification leads: the hadith of the day
/// it was sent for.
///
/// Carried as a string, `daily_hadith:<epochDay>`, with the day counted as
/// `epochDayOf` counts it.
class DailyHadithPayload {
  static const String _prefix = 'daily_hadith';

  /// Days from 1 January 1970 to the notification's day.
  final int epochDay;

  const DailyHadithPayload(this.epochDay);

  String encode() => '$_prefix:$epochDay';

  /// The payload [value] encodes, or null when it is anything else — such as
  /// the payload of another kind of notification.
  static DailyHadithPayload? tryParse(String? value) {
    final parts = value?.split(':');
    if (parts == null || parts.length != 2 || parts.first != _prefix) {
      return null;
    }
    final epochDay = int.tryParse(parts[1]);
    if (epochDay == null || epochDay < 0) return null;
    return DailyHadithPayload(epochDay);
  }

  @override
  bool operator ==(Object other) =>
      other is DailyHadithPayload && other.epochDay == epochDay;

  @override
  int get hashCode => epochDay.hashCode;
}
