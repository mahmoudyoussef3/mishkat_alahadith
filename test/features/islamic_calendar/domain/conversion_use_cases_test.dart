import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/date_conversion.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/convert_gregorian_to_hijri_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/convert_hijri_to_gregorian_use_case.dart';

import '../islamic_calendar_fakes.dart';

void main() {
  late FakeIslamicCalendarRepo repo;

  setUp(() => repo = FakeIslamicCalendarRepo());

  group('Gregorian to Hijri', () {
    test('converts with the astronomical cross-check', () async {
      final result = await ConvertGregorianToHijriUseCase(repo)(
        DateTime(2026, 11, 28),
      );

      final data = (result as ApiSuccess<ConversionResult>).data;
      expect(data.calendar.hijri, today1448);
      expect(data.astronomical, isNotNull);
      expect(repo.gregorianConversions.single, DateTime(2026, 11, 28));
    });

    test('converts without the cross-check when it fails', () async {
      repo.astronomical = const ApiResult.failure(offline);

      final result = await ConvertGregorianToHijriUseCase(repo)(
        DateTime(2026, 11, 28),
      );

      final data = (result as ApiSuccess<ConversionResult>).data;
      expect(data.calendar.hijri, today1448);
      expect(data.astronomical, isNull);
    });

    test('fails when the conversion fails', () async {
      repo.hijriFromGregorianResult = const ApiResult.failure(offline);

      final result = await ConvertGregorianToHijriUseCase(repo)(
        DateTime(2026, 11, 28),
      );

      expect((result as ApiFailure).failure, isA<NetworkFailure>());
    });
  });

  group('Hijri to Gregorian', () {
    test('converts the day asked', () async {
      final result = await ConvertHijriToGregorianUseCase(repo)(
        year: 1448,
        month: 7,
        day: 27,
      );

      final data = (result as ApiSuccess<ConversionResult>).data;
      expect(data.calendar.gregorian, DateTime.utc(2027, 1, 5));
      expect(repo.hijriConversions.single, (year: 1448, month: 7, day: 27));
    });

    test('passes on the refusal of a day the month lacks', () async {
      repo.gregorianFromHijriResult = const ApiResult.failure(invalidDay);

      final result = await ConvertHijriToGregorianUseCase(repo)(
        year: 1448,
        month: 6,
        day: 30,
      );

      expect(
        (result as ApiFailure).failure,
        isA<ServerFailure>().having((f) => f.statusCode, 'statusCode', 400),
      );
    });
  });
}
