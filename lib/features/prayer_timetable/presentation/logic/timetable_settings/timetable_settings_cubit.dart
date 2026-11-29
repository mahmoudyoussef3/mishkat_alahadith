import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/prayer_methods_catalogue.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/timetable_context.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_prayer_methods_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/timetable_settings_use_cases.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/prayer_timetable_messages.dart';

part 'timetable_settings_state.dart';

/// The calculation method, madhab and high-latitude rule of the timetables.
class TimetableSettingsCubit extends Cubit<TimetableSettingsState> {
  final GetPrayerMethodsUseCase _getMethods;
  final GetTimetableSettingsUseCase _getSettings;
  final SaveTimetableSettingsUseCase _saveSettings;

  TimetableSettingsCubit(this._getMethods, this._getSettings, this._saveSettings)
    : super(const TimetableSettingsLoading());

  Future<void> load() async {
    emit(const TimetableSettingsLoading());
    final settings = switch (await _getSettings()) {
      ApiSuccess(:final data) => data,
      ApiFailure() => TimetableSettings.defaults,
    };
    final catalogue = await _getMethods();
    if (isClosed) return;
    emit(switch (catalogue) {
      ApiSuccess(:final data) => TimetableSettingsReady(
        catalogue: data,
        saved: settings,
        selection: settings,
      ),
      ApiFailure(:final failure) => TimetableSettingsFailure(
        PrayerTimetableMessages.timetable(failure),
      ),
    });
  }

  void selectMethod(String key) =>
      _select((selection) => selection.withMethod(key));

  void selectMadhab(String key) =>
      _select((selection) => selection.withMadhab(key));

  /// Null for the server's default rule.
  void selectHighLatitudeRule(String? rule) =>
      _select((selection) => selection.withHighLatitudeRule(rule));

  Future<void> save() async {
    final ready = state;
    if (ready is! TimetableSettingsReady || ready.saving) return;
    emit(ready.copyWith(saving: true));
    final result = await _saveSettings(ready.selection);
    if (isClosed) return;
    emit(switch (result) {
      ApiSuccess(:final data) => TimetableSettingsSaved(data),
      ApiFailure(:final failure) => ready.copyWith(
        saving: false,
        saveError: PrayerTimetableMessages.settings(failure),
      ),
    });
  }

  void _select(TimetableSettings Function(TimetableSettings) change) {
    final ready = state;
    if (ready is! TimetableSettingsReady || ready.saving) return;
    emit(ready.copyWith(selection: change(ready.selection)));
  }
}
