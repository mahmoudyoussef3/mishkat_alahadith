import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/device_timezone_datasource.dart';

void main() {
  test('answers the device zone', () async {
    final source = DeviceTimezoneDataSource(
      readZone: () async => 'Asia/Karachi',
    );

    expect(await source.currentTimezone(), 'Asia/Karachi');
  });

  test('trims the zone the platform answers', () async {
    final source = DeviceTimezoneDataSource(readZone: () async => ' UTC\n');

    expect(await source.currentTimezone(), 'UTC');
  });

  test('answers none when the platform fails', () async {
    final source = DeviceTimezoneDataSource(
      readZone: () async => throw StateError('no channel'),
    );

    expect(await source.currentTimezone(), isNull);
  });

  test('answers none for something that is not a zone name', () async {
    final source = DeviceTimezoneDataSource(
      readZone: () async => 'Cairo; DROP TABLE',
    );

    expect(await source.currentTimezone(), isNull);
  });

  test('knows the shapes of IANA names', () {
    expect(
      [
        'Africa/Cairo',
        'America/Argentina/Buenos_Aires',
        'America/Port-au-Prince',
        'Etc/GMT+3',
        'UTC',
      ].every(DeviceTimezoneDataSource.isIanaZone),
      isTrue,
    );
    expect(
      [
        '',
        '/Cairo',
        'Africa//Cairo',
        '../etc',
        'a b',
      ].any(DeviceTimezoneDataSource.isIanaZone),
      isFalse,
    );
  });
}
