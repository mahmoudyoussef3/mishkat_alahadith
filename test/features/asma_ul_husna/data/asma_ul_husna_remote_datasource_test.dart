import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_client.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/data/datasources/asma_ul_husna_remote_datasource.dart';

import '../../../core/networking/ummah_api/ummah_api_test_doubles.dart';

void main() {
  // Offline, so nothing could leave the test even if a check let it pass.
  final remote = AsmaUlHusnaRemoteDataSource(
    UmmahApiClient(Dio(), FakeNetworkInfo(connected: false)),
  );

  test('refuses a name number below 1', () {
    expect(remote.getName(0), throwsArgumentError);
  });

  test('refuses a name number above 99', () {
    expect(remote.getName(100), throwsArgumentError);
  });

  test('refuses a day outside 1 to 7', () {
    expect(remote.getDailyNames(8), throwsArgumentError);
  });

  test('refuses an empty search', () {
    expect(remote.searchNames('  '), throwsArgumentError);
  });
}
