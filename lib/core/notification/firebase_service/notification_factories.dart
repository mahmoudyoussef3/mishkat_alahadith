
import 'package:mishkat_almasabih/core/notification/daily_ayah_payload.dart';
import 'package:mishkat_almasabih/core/notification/daily_hadith_payload.dart';
import 'package:mishkat_almasabih/core/notification/firebase_service/notification_handler.dart';
import 'package:mishkat_almasabih/core/notification/notification_payloads.dart';
import 'package:mishkat_almasabih/core/notification/surah_collection_payload.dart';

class NotificationHandlerFactory {
  static final Map<String, NotificationHandler> onTapHandler = {
    'project_status': ProjectStatus(),
    'order_status': OrderStatus(),
    'credit': AddCredit(),
    'cart': CheckCart(),
    'favorite': CheckFavorite(),
    NotificationPayloads.quranWird: OpenQuranWird(),
  };
  static NotificationHandler? getHandler(String type) {
    // Carries the ayah to open, so it is parsed rather than looked up.
    final dailyAyah = DailyAyahPayload.tryParse(type);
    if (dailyAyah != null) return OpenDailyAyah(dailyAyah);
    final dailyHadith = DailyHadithPayload.tryParse(type);
    if (dailyHadith != null) return OpenDailyHadith(dailyHadith);
    final collection = SurahCollectionPayload.tryParse(type);
    if (collection != null) return OpenSurahCollection(collection);
    return onTapHandler[type];
  }
}
