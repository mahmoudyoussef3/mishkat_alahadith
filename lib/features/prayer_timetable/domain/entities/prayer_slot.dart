/// The seven times of a prayer day, in the order they fall. Each name is
/// the key UmmahAPI gives the time under.
enum PrayerSlot {
  imsak,
  fajr,
  sunrise,
  dhuhr,
  asr,
  maghrib,
  isha;

  /// The times the current and next prayer are counted among: imsak only
  /// marks the end of suhoor, a few minutes before fajr.
  static const List<PrayerSlot> statusOrder = [
    fajr,
    sunrise,
    dhuhr,
    asr,
    maghrib,
    isha,
  ];

  /// The slot UmmahAPI names [key], or null for any other key.
  static PrayerSlot? fromKey(String? key) => _byKey[key];

  static final Map<String, PrayerSlot> _byKey = values.asNameMap();
}

/// A wall-clock time at the location, as a timetable prints it ("04:59").
class PrayerClock {
  final int hour;
  final int minute;

  const PrayerClock(this.hour, this.minute);

  /// Reads "HH:MM"; null for anything else.
  static PrayerClock? tryParse(String? text) {
    final match = _pattern.firstMatch(text?.trim() ?? '');
    if (match == null) return null;
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    if (hour > 23 || minute > 59) return null;
    return PrayerClock(hour, minute);
  }

  static final RegExp _pattern = RegExp(r'^(\d{1,2}):(\d{2})$');

  @override
  bool operator ==(Object other) =>
      other is PrayerClock && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}
