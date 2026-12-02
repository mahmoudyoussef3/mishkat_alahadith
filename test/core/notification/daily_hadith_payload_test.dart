import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/notification/daily_hadith_payload.dart';
import 'package:mishkat_almasabih/core/notification/firebase_service/notification_factories.dart';
import 'package:mishkat_almasabih/core/notification/firebase_service/notification_handler.dart';

void main() {
  const payload = DailyHadithPayload(20788);

  test('reads back what it writes', () {
    expect(DailyHadithPayload.tryParse(payload.encode()), payload);
  });

  test('is written as its prefix and day', () {
    expect(payload.encode(), 'daily_hadith:20788');
  });

  for (final other in [
    null,
    '',
    'daily_hadith',
    'daily_hadith:',
    'daily_hadith:x',
    'daily_hadith:-1',
    'daily_hadith:1:2',
    'daily_ayah:262:42:2',
    'quran_wird',
  ]) {
    test('reads "$other" as no daily hadith payload', () {
      expect(DailyHadithPayload.tryParse(other), isNull);
    });
  }

  test('a tap on it is handled by opening the daily hadith', () {
    expect(
      NotificationHandlerFactory.getHandler(payload.encode()),
      isA<OpenDailyHadith>(),
    );
  });
}
