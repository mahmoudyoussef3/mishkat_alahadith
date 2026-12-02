/// Where each reciter's portrait comes from: the title of their article on
/// Arabic Wikipedia, whose lead image is a Wikimedia Commons photo under a
/// free licence.
///
/// Keyed by the reciter's catalog name (lower-cased),
/// not by id, so a reordered catalogue cannot hand a reciter another's face.
/// A reciter missing here, or whose article has no photo, keeps the app's
/// lettered avatar.
abstract final class ReciterPhotoSources {
  static const Map<String, String> _titles = {
    'alafasy': 'مشاري العفاسي',
    'abdurrahmaan as-sudais': 'عبد الرحمن السديس',
    'abdul samad': 'عبد الباسط عبد الصمد',
    'abdul basit': 'عبد الباسط عبد الصمد',
    'abdul basit abdus samad': 'عبد الباسط عبد الصمد',
    'abu bakr ash-shaatree': 'أبو بكر الشاطري',
    'hani rifai': 'هاني الرفاعي',
    'husary': 'محمود خليل الحصري',
    'husary (mujawwad)': 'محمود خليل الحصري',
    'mahmoud khalil al-husary': 'محمود خليل الحصري',
    'hudhaify': 'علي الحذيفي',
    'ali al-hudhaifi': 'علي الحذيفي',
    'minshawi': 'محمد صديق المنشاوي',
    'minshawy (mujawwad)': 'محمد صديق المنشاوي',
    'muhammad siddiq al-minshawi (mujawwad)': 'محمد صديق المنشاوي',
    'saood bin ibraaheem ash-shuraym': 'سعود الشريم',
    'saud ash-shuraim': 'سعود الشريم',
    'yasser ad-dossari': 'ياسر الدوسري',
    'ahmed ibn ali al-ajamy': 'أحمد العجمي',
    'abdullah basfar': 'عبد الله بصفر',
    'ayman sowaid': 'أيمن سويد',
    'muhammad ayyoub': 'محمد أيوب',
    'muhammad ayyub': 'محمد أيوب',
    'muhammad jibreel': 'محمد جبريل',
    'mustafa ismail': 'مصطفى إسماعيل',
    'abdullah awad al-juhany': 'عبد الله عواد الجهني',
    'nasser al-qatami': 'ناصر القطامي',
    'khalid al-jalil': 'خالد الجليل',
    'salah al-budair': 'صلاح البدير',
    'bandar balila': 'بندر بليلة',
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
