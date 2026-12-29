import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/notification/daily_ayah_payload.dart';
import 'package:mishkat_almasabih/core/notification/firebase_service/notification_factories.dart';
import 'package:mishkat_almasabih/core/notification/firebase_service/notification_handler.dart';
import 'package:mishkat_almasabih/core/notification/surah_collection_payload.dart';

void main() {
  test('reads back the collection it was written for', () {
    const payload = SurahCollectionPayload('juz_amma');

    expect(SurahCollectionPayload.tryParse(payload.encode()), payload);
  });

  test('ignores the payload of another notification', () {
    const ayah = DailyAyahPayload(ayahId: 1, page: 1, surahNumber: 1);

    expect(SurahCollectionPayload.tryParse(ayah.encode()), isNull);
    expect(SurahCollectionPayload.tryParse('quran_wird'), isNull);
    expect(SurahCollectionPayload.tryParse(null), isNull);
  });

  test('refuses an id that is not a collection id', () {
    expect(SurahCollectionPayload.tryParse('surah_collection:'), isNull);
    expect(SurahCollectionPayload.tryParse('surah_collection:a:b'), isNull);
    expect(SurahCollectionPayload.tryParse('surah_collection:../x'), isNull);
  });

  test('a tapped collection reminder opens that collection', () {
    const payload = SurahCollectionPayload('friday');

    expect(
      NotificationHandlerFactory.getHandler(payload.encode()),
      isA<OpenSurahCollection>().having((h) => h.payload, 'payload', payload),
    );
  });
}
