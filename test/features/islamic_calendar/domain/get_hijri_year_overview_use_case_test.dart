import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/hijri_months.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/get_hijri_year_overview_use_case.dart';

import '../islamic_calendar_fakes.dart';

void main() {
  late FakeIslamicCalendarRepo repo;
  late GetHijriYearOverviewUseCase useCase;

  setUp(() {
    repo = FakeIslamicCalendarRepo();
    useCase = GetHijriYearOverviewUseCase(repo);
  });

  Future<HijriYearOverview> overview({int? year}) async =>
      ((await useCase(year: year)) as ApiSuccess<HijriYearOverview>).data;

  test('gives each month its length and its significance', () async {
    final result = await overview(year: 1448);

    expect(result.hijriYear, 1448);
    expect(result.totalDays, 355);
    expect(result.months.first.days, 29);
    expect(result.months.first.isSacred, isTrue);
    expect(
      result.months.first.significance,
      'First month, one of the four sacred months.',
    );
  });

  test('asks for the year given', () async {
    await useCase(year: 1450);

    expect(repo.yearsAsked.single, 1450);
  });

  test('takes the Arabic name from the month list when missing', () async {
    final result = await overview();

    expect(result.months.last.nameArabic, 'صَفَر');
  });

  test('still shows the months when the significances fail', () async {
    repo.months = const ApiResult.failure(offline);

    final result = await overview();

    expect(result.months, hasLength(2));
    // The year's own note stands in.
    expect(
      result.months.first.significance,
      'First month of the Islamic year.',
    );
    expect(result.months.last.significance, isNull);
  });

  test('fails when the year cannot be read', () async {
    repo.yearCalendar = const ApiResult.failure(offline);

    final result = await useCase(year: 1448);

    expect((result as ApiFailure).failure, isA<NetworkFailure>());
  });
}
