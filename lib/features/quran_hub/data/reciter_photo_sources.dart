/// Where each reciter's portrait comes from: the title of their article on
/// Arabic Wikipedia, whose lead image is a Wikimedia Commons photo under a
/// free licence.
///
/// Keyed by the reciter's English name as UmmahAPI spells it (lower-cased),
/// not by id, so a reordered catalogue cannot hand a reciter another's face.
/// A reciter missing here, or whose article has no photo, keeps the app's
/// lettered avatar.
abstract final class ReciterPhotoSources {
  static const Map<String, String> _titles = {
    'mishary rashid alafasy': 'مشاري العفاسي',
    'abdul rahman al-sudais': 'عبد الرحمن السديس',
    'abdul basit abdul samad': 'عبد الباسط عبد الصمد',
    'abdul basit abdul samad (mujawwad)': 'عبد الباسط عبد الصمد',
    'maher al muaiqly': 'ماهر المعيقلي',
    'saad al-ghamdi': 'سعد الغامدي',
    'hani ar-rifai': 'هاني الرفاعي',
    'abu bakr al shatri': 'أبو بكر الشاطري',
    'yasser al-dosari': 'ياسر الدوسري',
    'saud al-shuraim': 'سعود الشريم',
    'abdullah al-juhany': 'عبد الله عواد الجهني',
    'bandar baleela': 'بندر بليلة',
    'abdullah al-buajan': 'عبد الله البعيجان',
  };

  /// The article title for the reciter named [englishName], or null.
  static String? titleOf(String englishName) =>
      _titles[englishName.trim().toLowerCase()];
}
