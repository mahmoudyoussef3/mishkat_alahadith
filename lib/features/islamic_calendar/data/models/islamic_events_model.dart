import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

import 'calendar_date_models.dart';

/// An event of `/api/islamic-events`.
class IslamicEventModel {
  final int month;
  final int day;
  final String name;
  final String description;

  const IslamicEventModel({
    required this.month,
    required this.day,
    required this.name,
    this.description = '',
  });

  factory IslamicEventModel.fromJson(Map<String, dynamic> json) =>
      IslamicEventModel(
        month: json.integer('month'),
        day: json.integer('day'),
        name: json.string('name'),
        description: json.stringOr('description'),
      );
}

/// `/api/islamic-events`.
class IslamicEventsModel {
  final DateConversionModel today;
  final IslamicEventModel? next;
  final List<IslamicEventModel> events;
  final String? note;

  const IslamicEventsModel({
    required this.today,
    required this.events,
    this.next,
    this.note,
  });

  factory IslamicEventsModel.fromJson(Map<String, dynamic> json) {
    final next = json.objectOrNull('next_event');
    return IslamicEventsModel(
      today: DateConversionModel.fromJson(json.object('current_hijri_date')),
      next: next == null ? null : IslamicEventModel.fromJson(next),
      events: [
        for (final event in json.objects('events'))
          IslamicEventModel.fromJson(event),
      ],
      note: json.stringOrNull('note'),
    );
  }
}
