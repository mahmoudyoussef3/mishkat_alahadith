import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/hadith_collection_keys.dart';

/// Arabic labels for the hadith collections and the service's gradings.
abstract final class HadithCollectionLabels {
  /// A short Arabic name for the collection [key], for pills and
  /// references; [fallback] (or the key) for one it does not know.
  static String shortName(String key, {String? fallback}) => switch (key) {
    HadithCollectionKeys.bukhari => 'البخاري',
    HadithCollectionKeys.muslim => 'مسلم',
    HadithCollectionKeys.abuDawud => 'أبو داود',
    HadithCollectionKeys.tirmidhi => 'الترمذي',
    HadithCollectionKeys.ibnMajah => 'ابن ماجه',
    HadithCollectionKeys.nasai => 'النسائي',
    HadithCollectionKeys.malik => 'موطأ مالك',
    HadithCollectionKeys.nawawi => 'الأربعون النووية',
    HadithCollectionKeys.qudsi => 'الأحاديث القدسية',
    HadithCollectionKeys.dehlawi => 'أربعون الدهلوي',
    _ => fallback ?? key,
  };

  /// The service's grading of a whole book in Arabic: `Sahih` → «صحيح»,
  /// `Hasan/Sahih` → «حسن وصحيح», `Various` → «متفاوت»; any other text as
  /// it is.
  static String reliability(String raw) => switch (raw.trim().toLowerCase()) {
    'sahih' => 'صحيح',
    'hasan' => 'حسن',
    'hasan/sahih' || 'sahih/hasan' => 'حسن وصحيح',
    'various' => 'متفاوت',
    _ => raw.trim(),
  };
}
