import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

/// UmmahAPI's Quran answers as they come, read with [JsonRead]. Field names
/// follow the API (`GET /api/quran/...`); the mappers turn them into the
/// domain's entities.

class SurahModel {
  final int number;
  final String nameArabic;
  final String nameEnglish;
  final String nameComplex;
  final String nameTranslation;
  final String revelationPlace;
  final int revelationOrder;
  final int versesCount;
  final List<int> pages;
  final bool bismillahPre;

  const SurahModel({
    required this.number,
    required this.nameArabic,
    required this.nameEnglish,
    required this.nameComplex,
    required this.nameTranslation,
    required this.revelationPlace,
    required this.revelationOrder,
    required this.versesCount,
    required this.pages,
    required this.bismillahPre,
  });

  factory SurahModel.fromJson(Map<String, dynamic> json) => SurahModel(
    number: json.integer('number'),
    nameArabic: json.stringOr('name_arabic'),
    nameEnglish: json.stringOr('name_english'),
    nameComplex: json.stringOr('name_complex', json.stringOr('name_english')),
    nameTranslation: json.stringOr('name_translation'),
    revelationPlace: json.stringOr('revelation_place', 'makkah'),
    revelationOrder: json.intOrNull('revelation_order') ?? 0,
    versesCount: json.intOrNull('verses_count') ?? 0,
    pages: switch (json['pages']) {
      final List<dynamic> list => [
        for (final page in list)
          if (page is num) page.toInt(),
      ],
      _ => const [],
    },
    bismillahPre: json.flag('bismillah_pre'),
  );

  static List<SurahModel> listFrom(Map<String, dynamic> data) => [
    for (final surah in data.objects('surahs')) SurahModel.fromJson(surah),
  ];
}

class ReciterModel {
  final int id;
  final String name;
  final String nameArabic;
  final String style;

  const ReciterModel({
    required this.id,
    required this.name,
    required this.nameArabic,
    required this.style,
  });

  /// Reads both `{id, name, name_arabic}` and the verse audio's
  /// `{reciter_id, reciter, reciter_arabic}`.
  factory ReciterModel.fromJson(Map<String, dynamic> json) => ReciterModel(
    id: json.intOrNull('id') ?? json.integer('reciter_id'),
    name: json.stringOrNull('name') ?? json.stringOr('reciter'),
    nameArabic:
        json.stringOrNull('name_arabic') ?? json.stringOr('reciter_arabic'),
    style: json.stringOr('style', 'Murattal'),
  );

  static List<ReciterModel> listFrom(Map<String, dynamic> data) => [
    for (final reciter in data.objects('reciters'))
      ReciterModel.fromJson(reciter),
  ];
}

class LibraryInfoModel {
  final Map<String, dynamic> json;

  const LibraryInfoModel(this.json);

  int get totalSurahs => json.intOrNull('total_surahs') ?? 114;
  int get totalVerses => json.intOrNull('total_verses') ?? 6236;
  int get totalJuzs => json.intOrNull('total_juzs') ?? 30;
  int get totalPages => json.intOrNull('total_pages') ?? 604;
  List<String> get translations => json.strings('translations_available');
  List<String> get scripts => json.strings('scripts_available');
  int get recitersCount =>
      json.intOrNull('reciters_available') ?? json.objects('reciters').length;
  String get attribution => json.stringOr('attribution');
}

class VerseModel {
  final String verseKey;
  final int ayah;
  final String arabic;
  final String transliteration;
  final Map<String, String> translations;
  final String? audioUrl;
  final String? surahName;

  const VerseModel({
    required this.verseKey,
    required this.ayah,
    required this.arabic,
    required this.transliteration,
    required this.translations,
    this.audioUrl,
    this.surahName,
  });

  /// Reads a verse with every translation (`translations: {key: text}`) or
  /// with one (`translation` + `translation_source`).
  factory VerseModel.fromJson(Map<String, dynamic> json) {
    final translations = json.stringMap('translations');
    final single = json.stringOrNull('translation');
    final source = json.stringOrNull('translation_source');
    return VerseModel(
      verseKey: json.string('verse_key'),
      ayah: json.intOrNull('ayah') ?? _ayahOf(json.string('verse_key')),
      arabic: json.stringOr('arabic').trim(),
      transliteration: json.stringOr('transliteration'),
      translations: {
        ...translations,
        if (single != null) source ?? 'sahih_international': single,
      },
      audioUrl: json.objectOrNull('audio')?.stringOrNull('ayah_audio'),
      surahName: json.stringOrNull('surah_name'),
    );
  }

  int get surahNumber => int.tryParse(verseKey.split(':').first) ?? 0;

  static int _ayahOf(String verseKey) =>
      int.tryParse(verseKey.split(':').last) ?? 0;
}

class AyahAudioModel {
  final ReciterModel reciter;
  final String url;
  final String? surahUrl;

  const AyahAudioModel({
    required this.reciter,
    required this.url,
    this.surahUrl,
  });

  /// `{reciter_id, reciter, style, ayah_audio}` or `{id, name, name_arabic,
  /// style, audio_url}`.
  factory AyahAudioModel.fromJson(Map<String, dynamic> json) => AyahAudioModel(
    reciter: ReciterModel.fromJson(json),
    url: json.stringOrNull('ayah_audio') ?? json.stringOr('audio_url'),
    surahUrl:
        json.stringOrNull('surah_audio') ?? json.stringOrNull('full_surah_audio'),
  );
}

class SearchHitModel {
  final Map<String, dynamic> json;

  const SearchHitModel(this.json);

  String get verseKey => json.string('verse_key');
  int get surahNumber => json.integer('surah_number');
  String get surahName => json.stringOr('surah_name');
  int get ayah => json.integer('ayah');
  String get arabic => json.stringOr('arabic');
  String get transliteration => json.stringOr('transliteration');
  String get matchedIn => json.stringOr('matched_in');
  String get translation => json.stringOr('translation');
  String get translationSource => json.stringOr('translation_source');
}

class MushafWordModel {
  final Map<String, dynamic> json;

  const MushafWordModel(this.json);

  int get position => json.intOrNull('position') ?? 0;
  String get text => json.stringOr('text_uthmani');
  String get tajweed => json.stringOr('text_uthmani_tajweed', text);
  int get line => json.intOrNull('line_number') ?? 0;
  String get kind => json.stringOr('char_type_name', 'word');
  String get verseKey => json.stringOr('verse_key');
  int get surah => json.intOrNull('surah_number') ?? 0;
  int get ayah => json.intOrNull('ayah_number') ?? 0;
}

class WordModel {
  final Map<String, dynamic> json;

  const WordModel(this.json);

  int get position => json.intOrNull('position') ?? 0;
  String get arabic => json.stringOr('arabic');

  /// `{text, language_name}` in the API; a plain string read too.
  String get transliteration =>
      json.objectOrNull('transliteration')?.stringOr('text') ??
      json.stringOr('transliteration');
  String get translation => json.stringOr('translation');

  /// `word`; ayah-end markers are `end`.
  String get type => json.stringOr('type', 'word');
}

class SimilarVerseModel {
  final Map<String, dynamic> json;

  const SimilarVerseModel(this.json);

  String get verseKey => json.string('verse_key');
  int get surah => json.integer('surah');
  int get ayah => json.integer('ayah');
  String get surahNameArabic => json.stringOr('surah_name_arabic');
  String get surahNameEnglish => json.stringOr('surah_name_english');
  String get arabic => json.stringOr('arabic');
  String get translation => json.stringOr('translation');
  List<SimilarVerseModel> get similar => [
    for (final verse in json.objects('similar_verses')) SimilarVerseModel(verse),
  ];
}

class TafsirSourceModel {
  final Map<String, dynamic> json;

  const TafsirSourceModel(this.json);

  String get key => json.string('key');
  String get name => json.stringOr('name', key);
  String get language => json.stringOr('language');
  String get author => json.stringOr('author');
  String? get text => json.stringOrNull('text');
}
