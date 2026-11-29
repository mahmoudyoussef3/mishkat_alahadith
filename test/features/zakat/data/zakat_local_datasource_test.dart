import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/zakat/data/datasources/zakat_local_datasource.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('has no currency before one is chosen', () async {
    expect(await ZakatLocalDataSource().getCurrency(), isNull);
  });

  test('keeps the currency chosen', () async {
    await ZakatLocalDataSource().saveCurrency('SAR');

    expect(await ZakatLocalDataSource().getCurrency(), 'SAR');
  });
}
