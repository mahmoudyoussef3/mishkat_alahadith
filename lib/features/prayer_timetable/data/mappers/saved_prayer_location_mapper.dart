import '../../domain/entities/timetable_context.dart';
import '../models/saved_prayer_location_model.dart';

extension SavedPrayerLocationModelMapper on SavedPrayerLocationModel {
  TimetableLocation toEntity() {
    final name = cityName?.trim();
    return TimetableLocation(
      latitude: latitude,
      longitude: longitude,
      cityName: (name == null || name.isEmpty) ? null : name,
      isSaved: true,
    );
  }
}
