import '../domain/entities/reciter_portrait.dart';

/// Curated Wikimedia portraits, keyed by catalogue name rather than API ID.
/// Recording variants share the same file and disk cache entry.
abstract final class ReciterPhotoSources {
  static const _names = {
    'alafasy': 'مشاري العفاسي',
    'abdurrahmaan as-sudais': 'عبد الرحمن السديس',
    'abdul samad': 'عبد الباسط عبد الصمد',
    'abdul basit': 'عبد الباسط عبد الصمد',
    'abdul basit abdus samad': 'عبد الباسط عبد الصمد',
    'abu bakr ash-shaatree': 'أبو بكر الشاطري',
    'saood bin ibraaheem ash-shuraym': 'سعود الشريم',
    'saud ash-shuraim': 'سعود الشريم',
    'yasser ad-dossari': 'ياسر الدوسري',
    'abdullah awad al-juhany': 'عبد الله عواد الجهني',
    'bandar balila': 'بندر بليلة',
    'mishary rashid alafasy': 'مشاري العفاسي',
    'abdul rahman al-sudais': 'عبد الرحمن السديس',
    'abdul basit abdul samad': 'عبد الباسط عبد الصمد',
    'abdul basit abdul samad (mujawwad)': 'عبد الباسط عبد الصمد',
    'maher al muaiqly': 'ماهر المعيقلي',
    'saad al-ghamdi': 'سعد الغامدي',
    'abu bakr al shatri': 'أبو بكر الشاطري',
    'yasser al-dosari': 'ياسر الدوسري',
    'saud al-shuraim': 'سعود الشريم',
    'abdullah al-juhany': 'عبد الله عواد الجهني',
    'bandar baleela': 'بندر بليلة',
    'abdullah al-buajan': 'عبد الله البعيجان',
  };

  static const _portraits = {
    'مشاري العفاسي': ReciterPortrait(
      imageUrl:
          'https://upload.wikimedia.org/wikipedia/commons/thumb/2/24/%D0%9C%D0%B8%D1%88%D0%B0%D1%80%D0%B8_%D0%A0%D0%B0%D1%88%D0%B8%D0%B4.jpg/330px-%D0%9C%D0%B8%D1%88%D0%B0%D1%80%D0%B8_%D0%A0%D0%B0%D1%88%D0%B8%D0%B4.jpg',
      sourceUrl:
          'https://commons.wikimedia.org/wiki/File:%D0%9C%D0%B8%D1%88%D0%B0%D1%80%D0%B8_%D0%A0%D0%B0%D1%88%D0%B8%D0%B4.jpg',
      artist: 'http://quranic.ru/',
      license: 'Copyrighted free use',
    ),
    'عبد الرحمن السديس': ReciterPortrait(
      imageUrl:
          'https://upload.wikimedia.org/wikipedia/commons/thumb/1/18/Abdul-Rahman_Al-Sudais_%28Cropped%2C_2011%29.jpg/330px-Abdul-Rahman_Al-Sudais_%28Cropped%2C_2011%29.jpg',
      sourceUrl:
          'https://commons.wikimedia.org/wiki/File:Abdul-Rahman_Al-Sudais_(Cropped,_2011).jpg',
      artist: 'Prime Minister\'s Office',
      license: 'GODL-India',
    ),
    'عبد الباسط عبد الصمد': ReciterPortrait(
      imageUrl:
          'https://upload.wikimedia.org/wikipedia/commons/thumb/2/2c/Abdel_Basit_Abdel_Samad_1955.png/250px-Abdel_Basit_Abdel_Samad_1955.png',
      sourceUrl:
          'https://commons.wikimedia.org/wiki/File:Abdel_Basit_Abdel_Samad_1955.png',
      artist: 'Unknown author',
      license: 'Public domain',
    ),
    'ماهر المعيقلي': ReciterPortrait(
      imageUrl:
          'https://upload.wikimedia.org/wikipedia/commons/thumb/9/90/Maher_Al_Mueaqly.png/330px-Maher_Al_Mueaqly.png',
      sourceUrl: 'https://commons.wikimedia.org/wiki/File:Maher_Al_Mueaqly.png',
      artist: 'وليد أيوب',
      license: 'CC BY-SA 3.0',
    ),
    'سعد الغامدي': ReciterPortrait(
      imageUrl:
          'https://upload.wikimedia.org/wikipedia/commons/thumb/4/43/Saad_al_Ghamdi.jpg/330px-Saad_al_Ghamdi.jpg',
      sourceUrl: 'https://commons.wikimedia.org/wiki/File:Saad_al_Ghamdi.jpg',
      artist: 'الشيخ هيثم الدخين',
      license: 'CC BY-SA 4.0',
    ),
    'ياسر الدوسري': ReciterPortrait(
      imageUrl:
          'https://upload.wikimedia.org/wikipedia/commons/thumb/8/8b/Yasser_Al-Dosari_%28cropped%29.jpg/330px-Yasser_Al-Dosari_%28cropped%29.jpg',
      sourceUrl:
          'https://commons.wikimedia.org/wiki/File:Yasser_Al-Dosari_(cropped).jpg',
      artist: 'MAL MALDIVE',
      license: 'CC BY-SA 4.0',
    ),
    'سعود الشريم': ReciterPortrait(
      imageUrl:
          'https://upload.wikimedia.org/wikipedia/commons/thumb/5/5d/Saud_Shuraim_doing_the_Khutbah.png/330px-Saud_Shuraim_doing_the_Khutbah.png',
      sourceUrl:
          'https://commons.wikimedia.org/wiki/File:Saud_Shuraim_doing_the_Khutbah.png',
      artist: 'Sobi2203',
      license: 'CC BY-SA 4.0',
    ),
    'عبد الله عواد الجهني': ReciterPortrait(
      imageUrl:
          'https://upload.wikimedia.org/wikipedia/commons/thumb/2/25/Abdullah_Al_Juhany_%28Cropped%29.png/330px-Abdullah_Al_Juhany_%28Cropped%29.png',
      sourceUrl:
          'https://commons.wikimedia.org/wiki/File:Abdullah_Al_Juhany_(Cropped).png',
      artist: 'الشيخ هيثم الدخين',
      license: 'CC BY-SA 4.0',
    ),
    'بندر بليلة': ReciterPortrait(
      imageUrl:
          'https://upload.wikimedia.org/wikipedia/commons/thumb/8/87/Bandar_Baleela.jpg/330px-Bandar_Baleela.jpg',
      sourceUrl: 'https://commons.wikimedia.org/wiki/File:Bandar_Baleela.jpg',
      artist: 'محبين يحيى الزعبي',
      license: 'CC BY-SA 3.0',
    ),
    'عبد الله البعيجان': ReciterPortrait(
      imageUrl:
          'https://upload.wikimedia.org/wikipedia/commons/thumb/9/96/Abdullah_Al-Baijan.jpg/330px-Abdullah_Al-Baijan.jpg',
      sourceUrl:
          'https://commons.wikimedia.org/wiki/File:Abdullah_Al-Baijan.jpg',
      artist: 'ثورة صرمان 2025',
      license: 'CC0',
    ),
    'أبو بكر الشاطري': ReciterPortrait(
      imageUrl:
          'https://upload.wikimedia.org/wikipedia/ru/thumb/e/e6/Shatri.jpg/330px-Shatri.jpg',
      sourceUrl:
          'https://ru.wikipedia.org/wiki/%D0%A4%D0%B0%D0%B9%D0%BB:Shatri.jpg',
      artist: 'احمد',
      license: 'CC BY-SA 3.0',
    ),
  };

  static ReciterPortrait? forName(String name) =>
      _portraits[_names[name.trim().toLowerCase()]];
}
