import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/timetable_context.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_monthly_timetable_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_prayer_methods_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_qibla_direction_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_ramadan_timetable_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_timetable_context_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_upcoming_ramadan_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/timetable_settings_use_cases.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/monthly_timetable/monthly_timetable_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/prayer_timetable_messages.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/qibla/qibla_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/ramadan_timetable/ramadan_timetable_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/timetable_settings/timetable_settings_cubit.dart';

import '../prayer_timetable_fakes.dart';

void main() {
  late FakePrayerTimetableRepo repo;

  setUp(() => repo = FakePrayerTimetableRepo());

  group('month', () {
    MonthlyTimetableCubit build() => MonthlyTimetableCubit(
      GetTimetableContextUseCase(repo),
      GetMonthlyTimetableUseCase(repo),
      clock: () => DateTime(2026, 12, 28, 9),
    );

    test('starts on the current month with today marked', () async {
      final cubit = build();

      await cubit.load();

      final state = cubit.state as MonthlyTimetableLoaded;
      expect((state.year, state.month), (2026, 12));
      expect(state.todayIndex, 27);
      await cubit.close();
    });

    test('steps into the next year', () async {
      final cubit = build();
      await cubit.load();

      await cubit.showNextMonth();

      final state = cubit.state as MonthlyTimetableLoaded;
      expect((state.year, state.month), (2027, 1));
      expect(state.todayIndex, isNull);
      await cubit.close();
    });

    test('steps back and returns to the current month', () async {
      final cubit = build();
      await cubit.load();

      await cubit.showPreviousMonth();
      expect(cubit.isOnCurrentMonth, isFalse);
      await cubit.showCurrentMonth();

      expect(repo.monthRequests, [(2026, 12), (2026, 11), (2026, 12)]);
      await cubit.close();
    });

    test('a failure keeps the month it was for', () async {
      repo.month = (_, _) async => const ApiResult.failure(NetworkFailure());
      final cubit = build();

      await cubit.showNextMonth();

      final state = cubit.state as MonthlyTimetableFailure;
      expect((state.year, state.month), (2027, 1));
      expect(state.message, FailureMessages.noConnection);
      await cubit.close();
    });
  });

  group('Ramadan', () {
    RamadanTimetableCubit build() => RamadanTimetableCubit(
      GetTimetableContextUseCase(repo),
      GetUpcomingRamadanUseCase(repo),
      GetRamadanTimetableUseCase(repo),
      clock: () => DateTime(2027, 2, 10, 20),
    );

    setUp(() {
      repo.ramadan = (year, hijriYear) async => ApiResult.success(
        ramadanOf(
          year: year,
          hijriYear: hijriYear ?? year - 579,
          start: DateTime(year, 2, 8),
        ),
      );
    });

    test('opens on the current Ramadan with today found', () async {
      final cubit = build();

      await cubit.load();

      final state = cubit.state as RamadanTimetableLoaded;
      expect(state.year, 2027);
      expect(state.todayInRamadan?.day, 3);
      await cubit.close();
    });

    test('shows the year picked', () async {
      final cubit = build();
      await cubit.load();

      await cubit.showYear(2028);

      expect((cubit.state as RamadanTimetableLoaded).year, 2028);
      expect(repo.ramadanRequests.last, (2028, null));
      await cubit.close();
    });

    test('ignores a year the server does not cover', () async {
      final cubit = build();
      await cubit.load();
      final asked = repo.ramadanRequests.length;

      await cubit.showYear(2078);

      expect(repo.ramadanRequests, hasLength(asked));
      await cubit.close();
    });

    test('picks one of two Ramadans of the year', () async {
      final cubit = build();
      await cubit.showYear(2030);

      await cubit.showHijriYear(1452);

      expect(repo.ramadanRequests.last, (2030, 1452));
      expect((cubit.state as RamadanTimetableLoaded).timetable.hijriYear, 1452);
      await cubit.close();
    });

    test('a reload keeps the Ramadan picked', () async {
      final cubit = build();
      await cubit.showYear(2030);
      await cubit.showHijriYear(1452);

      await cubit.reload();

      expect(repo.ramadanRequests.last, (2030, 1452));
      await cubit.close();
    });

    test('a refused year says which years there are', () async {
      repo.ramadan =
          (_, _) async =>
              const ApiResult.failure(ServerFailure(FailureMessages.server, 400));
      final cubit = build();

      await cubit.showYear(2030);

      final state = cubit.state as RamadanTimetableFailure;
      expect(state.message, PrayerTimetableMessages.unsupportedRamadanYear);
      expect(state.year, 2030);
      await cubit.close();
    });
  });

  group('qibla', () {
    QiblaCubit build() =>
        QiblaCubit(GetTimetableContextUseCase(repo), GetQiblaDirectionUseCase(repo));

    test('loads the bearing from the saved location', () async {
      final cubit = build();

      await cubit.load();

      expect((cubit.state as QiblaLoaded).direction.bearing, 136.1);
      expect(repo.qiblaRequests.single, cairo);
      await cubit.close();
    });

    test('a failure shows its message', () async {
      repo.qibla = const ApiResult.failure(NetworkFailure());
      final cubit = build();

      await cubit.load();

      expect(
        (cubit.state as QiblaFailure).message,
        FailureMessages.noConnection,
      );
      await cubit.close();
    });

    test('a new saved location reloads it on coming back', () async {
      final cubit = build();
      await cubit.load();
      repo.location = alexandria;

      await cubit.reloadIfLocationChanged();

      expect(repo.qiblaRequests, [cairo, alexandria]);
      await cubit.close();
    });
  });

  group('settings', () {
    TimetableSettingsCubit build() => TimetableSettingsCubit(
      GetPrayerMethodsUseCase(repo),
      GetTimetableSettingsUseCase(repo),
      SaveTimetableSettingsUseCase(repo),
    );

    test('offer the catalogue with the saved settings selected', () async {
      final cubit = build();

      await cubit.load();

      final state = cubit.state as TimetableSettingsReady;
      expect(state.selection, TimetableSettings.defaults);
      expect(state.hasChanges, isFalse);
      await cubit.close();
    });

    test('a choice changes the selection, not what is saved', () async {
      final cubit = build();
      await cubit.load();

      cubit
        ..selectMethod('UmmAlQura')
        ..selectMadhab('Hanafi')
        ..selectHighLatitudeRule('recommended');

      final state = cubit.state as TimetableSettingsReady;
      expect(
        state.selection,
        const TimetableSettings(
          method: 'UmmAlQura',
          madhab: 'Hanafi',
          highLatitudeRule: 'recommended',
        ),
      );
      expect(repo.settings, TimetableSettings.defaults);
      await cubit.close();
    });

    test('saving keeps the selection', () async {
      final cubit = build();
      await cubit.load();
      cubit.selectMethod('UmmAlQura');

      await cubit.save();

      expect(cubit.state, isA<TimetableSettingsSaved>());
      expect(repo.settings.method, 'UmmAlQura');
      await cubit.close();
    });

    test('a save that fails says so and keeps the choices', () async {
      repo.failSettingsSave = true;
      final cubit = build();
      await cubit.load();
      cubit.selectMethod('UmmAlQura');

      await cubit.save();

      final state = cubit.state as TimetableSettingsReady;
      expect(state.saveError, PrayerTimetableMessages.settingsNotSaved);
      expect(state.selection.method, 'UmmAlQura');
      await cubit.close();
    });

    test('a catalogue that cannot be had shows the failure', () async {
      repo.catalogue = const ApiResult.failure(NetworkFailure());
      final cubit = build();

      await cubit.load();

      expect(cubit.state, isA<TimetableSettingsFailure>());
      await cubit.close();
    });
  });
}
