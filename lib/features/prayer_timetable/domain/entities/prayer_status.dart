import 'prayer_slot.dart';

/// Where a moment falls in the prayer day: the prayer whose time it is and
/// the one that comes next.
class PrayerStatus {
  /// Null before fajr, when no time of the day has come yet.
  final PrayerSlot? current;
  final PrayerSlot next;
  final DateTime nextAt;

  /// Never negative.
  final Duration remaining;

  /// Whether [next] is tomorrow's fajr, the day's last time having passed.
  final bool nextIsTomorrow;

  const PrayerStatus({
    required this.current,
    required this.next,
    required this.nextAt,
    required this.remaining,
    this.nextIsTomorrow = false,
  });

  @override
  bool operator ==(Object other) =>
      other is PrayerStatus &&
      other.current == current &&
      other.next == next &&
      other.nextAt == nextAt &&
      other.remaining == remaining &&
      other.nextIsTomorrow == nextIsTomorrow;

  @override
  int get hashCode =>
      Object.hash(current, next, nextAt, remaining, nextIsTomorrow);

  @override
  String toString() =>
      'PrayerStatus(current: $current, next: $next, remaining: $remaining)';
}
