import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_client.dart';
import 'package:mishkat_almasabih/features/islamic_names/data/datasources/islamic_names_remote_datasource.dart';

import '../../../core/networking/ummah_api/ummah_api_test_doubles.dart';

void main() {
  // Every case below is refused before a request is made.
  final remote = IslamicNamesRemoteDataSource(
    UmmahApiClient(Dio(), FakeNetworkInfo()),
  );

  test('refuses an id below 1', () {
    expect(() => remote.getName(0), throwsRangeError);
  });

  test('refuses an id above 210', () {
    expect(() => remote.getName(211), throwsRangeError);
  });

  test('refuses a page limit above 210', () {
    expect(() => remote.getNames(limit: 211), throwsRangeError);
  });

  test('refuses a page before the first', () {
    expect(() => remote.getNames(page: 0), throwsRangeError);
  });

  test('refuses a gender filter the API does not take', () {
    expect(() => remote.getRandomName(gender: 'unisex'), throwsArgumentError);
  });

  test('refuses an empty search', () {
    expect(() => remote.searchNames('  '), throwsArgumentError);
  });

  test('refuses a search limit above 50', () {
    expect(() => remote.searchNames('light', limit: 51), throwsRangeError);
  });
}
