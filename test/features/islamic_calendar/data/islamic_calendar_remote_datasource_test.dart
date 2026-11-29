import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_endpoints.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/data/datasources/islamic_calendar_remote_datasource.dart';

import '../islamic_calendar_fakes.dart';

void main() {
  late FakeUmmahApiClient client;
  late IslamicCalendarRemoteDataSource remote;

  setUp(() {
    client = FakeUmmahApiClient();
    remote = IslamicCalendarRemoteDataSource(client);
  });

  test('asks /hijri-date for a date as YYYY-MM-DD', () async {
    await remote.hijriDate(date: DateTime(2026, 3, 5));

    expect(client.requests.single.path, UmmahApiEndpoints.hijriDate);
    expect(client.requests.single.query, {
      'date': '2026-03-05',
      'timezone': null,
    });
  });

  test('asks /today-hijri in the zone given', () async {
    await remote.todayHijri(timezone: 'Africa/Cairo');

    expect(client.requests.single.path, UmmahApiEndpoints.todayHijri);
    expect(client.requests.single.query, {'timezone': 'Africa/Cairo'});
  });

  test('asks /gregorian-date for a Hijri day', () async {
    await remote.gregorianDate(year: 1448, month: 9, day: 1);

    expect(client.requests.single.path, UmmahApiEndpoints.gregorianDate);
    expect(client.requests.single.query, {'year': 1448, 'month': 9, 'day': 1});
  });

  test('asks /moon/hijri with the date in parts', () async {
    await remote.moonHijri(DateTime(2026, 11, 28));

    expect(client.requests.single.path, UmmahApiEndpoints.moonHijri);
    expect(client.requests.single.query, {
      'year': 2026,
      'month': 11,
      'day': 28,
    });
  });

  test('asks /moon/phases for a count', () async {
    await remote.moonPhases(count: 12);

    expect(client.requests.single.query, {'count': 12});
  });

  test('refuses a Gregorian day before the calendar', () async {
    await expectLater(
      remote.hijriDate(date: DateTime(1937, 3, 13)),
      throwsArgumentError,
    );
    expect(client.requests, isEmpty);
  });

  test('refuses a Hijri year after 1500', () async {
    await expectLater(
      remote.moonGregorian(year: 1501, month: 1, day: 1),
      throwsArgumentError,
    );
  });

  test('refuses a 31st Hijri day', () async {
    await expectLater(
      remote.gregorianDate(year: 1448, month: 1, day: 31),
      throwsArgumentError,
    );
  });

  test('refuses more than 24 new moons', () async {
    await expectLater(remote.moonPhases(count: 25), throwsArgumentError);
  });

  test('refuses a zone that is not an IANA name', () async {
    await expectLater(
      remote.islamicEvents(timezone: 'Cairo?x=1'),
      throwsArgumentError,
    );
  });

  test('writes dates as YYYY-MM-DD', () {
    expect(
      IslamicCalendarRemoteDataSource.isoDate(DateTime(1999, 1, 2)),
      '1999-01-02',
    );
  });
}
