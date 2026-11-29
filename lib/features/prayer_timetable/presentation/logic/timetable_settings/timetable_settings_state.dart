part of 'timetable_settings_cubit.dart';

@immutable
sealed class TimetableSettingsState {
  const TimetableSettingsState();
}

final class TimetableSettingsLoading extends TimetableSettingsState {
  const TimetableSettingsLoading();
}

final class TimetableSettingsFailure extends TimetableSettingsState {
  final String message;

  const TimetableSettingsFailure(this.message);
}

/// The choices on screen; [selection] is kept only on save.
final class TimetableSettingsReady extends TimetableSettingsState {
  final PrayerMethodsCatalogue catalogue;
  final TimetableSettings saved;
  final TimetableSettings selection;
  final bool saving;

  /// Why the last save failed, until the next attempt.
  final String? saveError;

  const TimetableSettingsReady({
    required this.catalogue,
    required this.saved,
    required this.selection,
    this.saving = false,
    this.saveError,
  });

  bool get hasChanges => selection != saved;

  TimetableSettingsReady copyWith({
    TimetableSettings? selection,
    bool? saving,
    String? saveError,
  }) => TimetableSettingsReady(
    catalogue: catalogue,
    saved: saved,
    selection: selection ?? this.selection,
    saving: saving ?? this.saving,
    saveError: saveError,
  );
}

/// The selection was kept; the sheet closes and the timetables reload.
final class TimetableSettingsSaved extends TimetableSettingsState {
  final TimetableSettings settings;

  const TimetableSettingsSaved(this.settings);
}
