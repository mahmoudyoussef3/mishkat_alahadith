import 'date_conversion.dart';

/// A yearly observance on a fixed Hijri day.
class IslamicEvent {
  final int month;
  final int day;

  /// As UmmahAPI names it, in English ("Day of Arafah").
  final String name;

  /// In English; may be empty.
  final String description;

  const IslamicEvent({
    required this.month,
    required this.day,
    required this.name,
    this.description = '',
  });

  bool fallsOn({required int month, required int day}) =>
      this.month == month && this.day == day;
}

/// The event UmmahAPI says comes next after today.
class NextIslamicEvent {
  final String name;
  final int month;
  final int day;

  const NextIslamicEvent({
    required this.name,
    required this.month,
    required this.day,
  });
}

/// `/api/islamic-events` as read: today, the next event and all of them.
class IslamicEventsCalendar {
  final DateConversion today;
  final NextIslamicEvent? next;
  final List<IslamicEvent> events;

  /// The caveat about local sighting, in English.
  final String? note;

  const IslamicEventsCalendar({
    required this.today,
    required this.events,
    this.next,
    this.note,
  });
}

/// The next event placed in time.
class UpcomingIslamicEvent {
  final IslamicEvent event;

  /// The Hijri year it next falls in.
  final int hijriYear;

  /// Its Gregorian day, at UTC midnight; null when it could not be
  /// converted.
  final DateTime? gregorianDate;

  /// Days from today to it, 0 being today; null with [gregorianDate].
  final int? daysRemaining;

  const UpcomingIslamicEvent({
    required this.event,
    required this.hijriYear,
    this.gregorianDate,
    this.daysRemaining,
  });
}

/// What the calendar home and the events screen show of the events.
class IslamicEventsOverview {
  final DateConversion today;
  final List<IslamicEvent> events;
  final UpcomingIslamicEvent? upcoming;
  final String? note;

  const IslamicEventsOverview({
    required this.today,
    required this.events,
    this.upcoming,
    this.note,
  });

  /// Whether [event] is the one coming next.
  bool isUpcoming(IslamicEvent event) {
    final next = upcoming?.event;
    return next != null && event.fallsOn(month: next.month, day: next.day);
  }
}
