part of 'islamic_calendar_home_cubit.dart';

/// The calendar home: today's date, the moon and the events, each loaded
/// on its own.
@immutable
final class IslamicCalendarHomeState {
  final CalendarSection<DateConversion> today;
  final CalendarSection<MoonSnapshot> moon;
  final CalendarSection<IslamicEventsOverview> events;

  const IslamicCalendarHomeState({
    this.today = const SectionLoading(),
    this.moon = const SectionLoading(),
    this.events = const SectionLoading(),
  });

  IslamicCalendarHomeState copyWith({
    CalendarSection<DateConversion>? today,
    CalendarSection<MoonSnapshot>? moon,
    CalendarSection<IslamicEventsOverview>? events,
  }) => IslamicCalendarHomeState(
    today: today ?? this.today,
    moon: moon ?? this.moon,
    events: events ?? this.events,
  );
}
