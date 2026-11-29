/// The keys of the hadith collections UmmahAPI serves. Any other key is
/// refused by the service (404 on random, 400 on search).
abstract final class HadithCollectionKeys {
  static const String bukhari = 'bukhari';
  static const String muslim = 'muslim';
  static const String abuDawud = 'abudawud';
  static const String tirmidhi = 'tirmidhi';
  static const String ibnMajah = 'ibnmajah';
  static const String nasai = 'nasai';
  static const String malik = 'malik';
  static const String nawawi = 'nawawi';
  static const String qudsi = 'qudsi';
  static const String dehlawi = 'dehlawi';

  /// Every key, in the order the service lists the collections.
  static const List<String> all = [
    bukhari,
    muslim,
    abuDawud,
    tirmidhi,
    ibnMajah,
    nasai,
    malik,
    nawawi,
    qudsi,
    dehlawi,
  ];

  static bool isKnown(String key) => all.contains(key);
}
