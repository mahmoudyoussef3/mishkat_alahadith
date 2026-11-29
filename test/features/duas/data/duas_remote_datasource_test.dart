import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_client.dart';
import 'package:mishkat_almasabih/features/duas/data/datasources/duas_remote_datasource.dart';

import '../../../core/networking/ummah_api/ummah_api_test_doubles.dart';

void main() {
  // Offline, so nothing could leave the test even if a check let it pass.
  final remote = DuasRemoteDataSource(
    UmmahApiClient(Dio(), FakeNetworkInfo(connected: false)),
  );

  test('refuses an empty search before sending it', () {
    expect(remote.searchDuas('   '), throwsArgumentError);
  });

  test('refuses an overlong search before sending it', () {
    expect(remote.searchDuas('a' * 101), throwsArgumentError);
  });

  test('refuses a category id that is not a plain key', () {
    expect(remote.getCategoryDuas('../health'), throwsArgumentError);
  });

  test('refuses a dua id below 1', () {
    expect(remote.getDua(0), throwsArgumentError);
  });
}
