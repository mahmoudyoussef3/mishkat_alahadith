import 'package:mishkat_almasabih/core/errors/failures.dart';

/// User messages for the timetable failures. [Failure.message] is already
/// Arabic; the server's validation refusals (400) get a message of their
/// own, since the generic one would not say what to change.
abstract final class PrayerTimetableMessages {
  static const String invalidSettings =
      'تعذّر حساب المواقيت بهذه الإعدادات. جرّب طريقة حساب أخرى من الإعدادات.';
  static const String unsupportedRamadanYear =
      'لا تتوفر إمساكية رمضان لهذه السنة. اختر سنة بين ١٩٣٨ و٢٠٧٧.';
  static const String settingsNotSaved =
      'تعذّر حفظ الإعدادات، حاول مرة أخرى.';

  static String timetable(Failure failure) => switch (failure) {
    ServerFailure(statusCode: 400) => invalidSettings,
    _ => failure.message,
  };

  static String ramadan(Failure failure) => switch (failure) {
    ServerFailure(statusCode: 400) => unsupportedRamadanYear,
    _ => failure.message,
  };

  static String settings(Failure failure) => switch (failure) {
    CacheFailure() => settingsNotSaved,
    _ => failure.message,
  };
}
