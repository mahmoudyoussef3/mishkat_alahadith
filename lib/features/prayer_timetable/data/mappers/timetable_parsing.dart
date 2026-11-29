import '../../domain/entities/prayer_slot.dart';

/// Readers the timetable mappers share. They throw a [FormatException] for
/// what cannot be read, which the fetcher reports as an unreadable answer.
abstract final class TimetableParsing {
  /// "2026-11-28" as that calendar day.
  static DateTime date(String text) {
    final parsed = DateTime.tryParse(text.trim());
    if (parsed == null) throw FormatException('Unreadable date "$text"');
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  /// "04:59" as a clock time.
  static PrayerClock clock(String text) =>
      PrayerClock.tryParse(text) ??
      (throw FormatException('Unreadable time "$text"'));
}
