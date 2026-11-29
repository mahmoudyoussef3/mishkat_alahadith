import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/date_conversion.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/hijri_date.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/convert_gregorian_to_hijri_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/convert_hijri_to_gregorian_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/date_converter/date_converter_cubit.dart';

import '../islamic_calendar_fakes.dart';

void main() {
  late FakeIslamicCalendarRepo repo;
  late DateConverterCubit cubit;

  setUp(() {
    repo = FakeIslamicCalendarRepo();
    cubit = DateConverterCubit(
      ConvertGregorianToHijriUseCase(repo),
      ConvertHijriToGregorianUseCase(repo),
      now: () => DateTime(2026, 11, 28, 15),
    );
  });

  tearDown(() => cubit.close());

  ConversionResult loaded() => (cubit.state.outcome as ConversionLoaded).result;

  test('opens on today, Gregorian to Hijri', () async {
    await cubit.load();

    expect(cubit.state.direction, ConversionDirection.gregorianToHijri);
    expect(repo.gregorianConversions.single, DateTime.utc(2026, 11, 28));
    expect(loaded().calendar.hijri, today1448);
  });

  test('a conversion fills the Hijri input with its answer', () async {
    await cubit.load();

    expect(
      cubit.state.hijriInput,
      const HijriDayInput(year: 1448, month: 6, day: 18),
    );
  });

  test('converts a Hijri day picked', () async {
    await cubit.selectHijri(year: 1448, month: 7, day: 27);

    expect(cubit.state.direction, ConversionDirection.hijriToGregorian);
    expect(repo.hijriConversions.single, (year: 1448, month: 7, day: 27));
    expect(cubit.state.gregorianInput, DateTime.utc(2027, 1, 5));
  });

  test('changes one part of the Hijri day at a time', () async {
    await cubit.load();

    await cubit.selectHijri(month: 9);

    expect(repo.hijriConversions.single, (year: 1448, month: 9, day: 18));
  });

  test('swapping converts the other way, from the answer', () async {
    await cubit.load();

    await cubit.swap();

    expect(cubit.state.direction, ConversionDirection.hijriToGregorian);
    expect(repo.hijriConversions.single, (year: 1448, month: 6, day: 18));
  });

  test('says in Arabic that a 30th the month lacks does not exist', () async {
    repo.gregorianFromHijriResult = const ApiResult.failure(invalidDay);

    await cubit.selectHijri(year: 1448, month: 6, day: 30);

    final failure = cubit.state.outcome as ConversionFailure;
    expect(failure.message, DateConverterCubit.invalidHijriDayMessage);
    expect(failure.isInvalidDay, isTrue);
  });

  test('says a Gregorian day the calendar refuses is out of range', () async {
    repo.hijriFromGregorianResult = const ApiResult.failure(invalidDay);

    await cubit.selectGregorian(DateTime(2000, 1, 1));

    expect(
      (cubit.state.outcome as ConversionFailure).message,
      DateConverterCubit.outOfRangeMessage,
    );
  });

  test(
    'shows the failure message when the service cannot be reached',
    () async {
      repo.hijriFromGregorianResult = const ApiResult.failure(offline);

      await cubit.load();

      final failure = cubit.state.outcome as ConversionFailure;
      expect(failure.message, offline.message);
      expect(failure.isInvalidDay, isFalse);
    },
  );

  test('holds a Gregorian day to the calendar span', () async {
    await cubit.selectGregorian(DateTime(1900, 5, 5));

    expect(repo.gregorianConversions.single, DateTime.utc(1937, 3, 14));
  });

  test('holds a Hijri year to 1356–1500', () async {
    await cubit.selectHijri(year: 1600, month: 1, day: 1);

    expect(repo.hijriConversions.single.year, 1500);
  });

  test('converts today again on request', () async {
    await cubit.selectGregorian(DateTime(2027, 1, 1));

    await cubit.selectToday();

    expect(repo.gregorianConversions.last, DateTime.utc(2026, 11, 28));
  });

  test('shows the answer with the astronomical cross-check', () async {
    repo.astronomical = ApiResult.success(
      AstronomicalConversion(
        gregorian: DateTime.utc(2026, 11, 28),
        hijri: const HijriDate(year: 1448, month: 6, day: 18),
        isSacredMonth: false,
      ),
    );

    await cubit.load();

    expect(loaded().astronomical?.hijri.day, 18);
  });
}
