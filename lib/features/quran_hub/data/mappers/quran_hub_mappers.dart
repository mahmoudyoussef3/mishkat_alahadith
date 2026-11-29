import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

import '../../domain/entities/hub_audio.dart';
import '../../domain/entities/hub_catalog.dart';
import '../../domain/entities/hub_reading.dart';
import '../../domain/entities/hub_study.dart';
import '../models/quran_hub_models.dart';

extension SurahModelMapper on SurahModel {
  HubSurah toEntity() => HubSurah(
    number: number,
    nameArabic: nameArabic,
    nameEnglish: nameEnglish,
    nameComplex: nameComplex,
    nameTranslation: nameTranslation,
    revelationPlace: RevelationPlace.parse(revelationPlace),
    revelationOrder: revelationOrder,
    versesCount: versesCount,
    startPage: pages.firstOrNull ?? 0,
    endPage: pages.lastOrNull ?? 0,
    bismillahPre: bismillahPre,
  );
}

extension ReciterModelMapper on ReciterModel {
  HubReciter toEntity() => HubReciter(
    id: id,
    name: name,
    nameArabic: nameArabic,
    style: ReciterStyle.parse(style),
  );
}

extension LibraryInfoModelMapper on LibraryInfoModel {
  QuranLibraryInfo toEntity() => QuranLibraryInfo(
    totalSurahs: totalSurahs,
    totalVerses: totalVerses,
    totalJuzs: totalJuzs,
    totalPages: totalPages,
    translations: translations,
    scripts: scripts,
    recitersCount: recitersCount,
    attribution: attribution,
  );
}

extension VerseModelMapper on VerseModel {
  HubVerse toEntity({int? surahNumber}) => HubVerse(
    verseKey: verseKey,
    surahNumber: surahNumber ?? this.surahNumber,
    ayah: ayah,
    arabic: arabic,
    transliteration: transliteration,
    translations: translations,
    audioUrl: audioUrl,
    surahName: surahName,
  );
}

extension AyahAudioModelMapper on AyahAudioModel {
  ReciterAyahAudio toEntity() => ReciterAyahAudio(
    reciterId: reciter.id,
    reciterName: reciter.name,
    reciterNameArabic: reciter.nameArabic,
    style: ReciterStyle.parse(reciter.style),
    url: url,
  );
}

extension SimilarVerseModelMapper on SimilarVerseModel {
  SimilarVerse toEntity() => SimilarVerse(
    verseKey: verseKey,
    surah: surah,
    ayah: ayah,
    surahNameArabic: surahNameArabic,
    surahNameEnglish: surahNameEnglish,
    arabic: arabic,
    translation: translation,
  );

  MutashabihEntry toEntry() => MutashabihEntry(
    verse: toEntity(),
    similar: [for (final verse in similar) verse.toEntity()],
  );
}

extension TafsirSourceModelMapper on TafsirSourceModel {
  TafsirSource toEntity() =>
      TafsirSource(key: key, name: name, language: language, author: author);
}

/// Whole answers → entities. Each reads one endpoint's `data`.
abstract final class QuranHubParsers {
  static QuranLibraryInfo info(Map<String, dynamic> data) =>
      LibraryInfoModel(data).toEntity();

  static List<HubSurah> surahs(Map<String, dynamic> data) {
    final surahs = [for (final s in SurahModel.listFrom(data)) s.toEntity()];
    if (surahs.isEmpty) throw const FormatException('No surahs');
    return surahs;
  }

  static List<HubReciter> reciters(Map<String, dynamic> data) {
    final reciters = [for (final r in ReciterModel.listFrom(data)) r.toEntity()];
    if (reciters.isEmpty) throw const FormatException('No reciters');
    return reciters;
  }

  static SurahReading surahReading(
    Map<String, dynamic> data, {
    required QuranScript script,
    required QuranTranslation translation,
    int? reciterId,
  }) {
    final surah = SurahModel.fromJson(data.object('surah')).toEntity();
    return SurahReading(
      surah: surah,
      verses: [
        for (final verse in data.objects('verses'))
          VerseModel.fromJson(verse).toEntity(surahNumber: surah.number),
      ],
      script: script,
      translation: translation,
      reciterId: reciterId,
    );
  }

  static AyahDetail ayahDetail(Map<String, dynamic> data) {
    final surah = data.object('surah');
    final number = surah.integer('number');
    return AyahDetail(
      surahNumber: number,
      surahNameArabic: surah.stringOr('name_arabic'),
      surahNameEnglish: surah.stringOr('name_english'),
      surahNameTranslation: surah.stringOr('name_translation'),
      verse: VerseModel.fromJson(
        data.object('verse'),
      ).toEntity(surahNumber: number),
    );
  }

  static FeaturedAyah featured(Map<String, dynamic> data) {
    final surah = data.object('surah');
    final number = surah.integer('number');
    return FeaturedAyah(
      surahNumber: number,
      surahNameArabic: surah.stringOr('name_arabic'),
      surahNameEnglish: surah.stringOr('name_english'),
      verse: VerseModel.fromJson(
        data.object('verse'),
      ).toEntity(surahNumber: number),
      audio: [
        for (final audio in data.objects('audio'))
          AyahAudioModel.fromJson(audio).toEntity(),
      ],
    );
  }

  static HubSearchResults search(Map<String, dynamic> data) => HubSearchResults(
    query: data.stringOr('query'),
    hits: [
      for (final json in data.objects('results'))
        switch (SearchHitModel(json)) {
          final hit => HubSearchHit(
            verseKey: hit.verseKey,
            surahNumber: hit.surahNumber,
            surahName: hit.surahName,
            ayah: hit.ayah,
            arabic: hit.arabic,
            transliteration: hit.transliteration,
            matchedIn: hit.matchedIn,
            translation: hit.translation,
            translationSource: hit.translationSource,
          ),
        },
    ],
  );

  static JuzReading juz(Map<String, dynamic> data) => JuzReading(
    juzNumber: data.integer('juz_number'),
    verses: [
      for (final verse in data.objects('verses'))
        VerseModel.fromJson(verse).toEntity(),
    ],
  );

  static MushafPageWords page(Map<String, dynamic> data) => MushafPageWords(
    page: data.integer('page'),
    totalPages: data.intOrNull('total_pages') ?? 604,
    linesPerPage: data.intOrNull('lines_per_page') ?? 15,
    words: [
      for (final json in data.objects('words'))
        switch (MushafWordModel(json)) {
          final word => MushafWord(
            position: word.position,
            text: word.text,
            tajweedText: word.tajweed,
            line: word.line,
            kind: word.kind,
            verseKey: word.verseKey,
            surahNumber: word.surah,
            ayahNumber: word.ayah,
          ),
        },
    ],
  );

  static AyahWords ayahWords(Map<String, dynamic> data) => AyahWords(
    surah: data.integer('surah'),
    ayah: data.integer('ayah'),
    verseKey: data.stringOr('verse_key'),
    words: [
      for (final json in data.objects('words'))
        switch (WordModel(json)) {
          final word when word.type == 'word' => QuranWord(
            position: word.position,
            arabic: word.arabic,
            transliteration: word.transliteration,
            translation: word.translation,
          ),
          _ => null,
        },
    ].nonNulls.toList(),
  );

  static SurahWords surahWords(Map<String, dynamic> data) => SurahWords(
    surah: data.integer('surah'),
    verses: [for (final verse in data.objects('verses')) ayahWords(verse)],
  );

  static SurahAudio surahAudio(Map<String, dynamic> data) {
    final surah = data.object('surah');
    return SurahAudio(
      surahNumber: surah.integer('number'),
      surahNameArabic: surah.stringOr('name_arabic'),
      surahNameEnglish: surah.stringOr('name_english'),
      reciter: ReciterModel.fromJson(data.object('reciter')).toEntity(),
      fullSurahUrl: data.stringOr('full_surah_audio'),
      ayahs: [
        for (final ayah in data.objects('ayah_by_ayah'))
          AyahAudioRef(
            verseKey: ayah.stringOr('verse_key'),
            ayah: ayah.integer('ayah'),
            url: ayah.string('audio_url'),
          ),
      ],
    );
  }

  static SurahRecitations surahRecitations(Map<String, dynamic> data) {
    final surah = data.object('surah');
    return SurahRecitations(
      surahNumber: surah.integer('number'),
      surahNameArabic: surah.stringOr('name_arabic'),
      surahNameEnglish: surah.stringOr('name_english'),
      versesCount: surah.intOrNull('verses_count') ?? 0,
      recordings: [
        for (final json in data.objects('reciters'))
          (
            ReciterModel.fromJson(json).toEntity(),
            json.stringOr('full_surah_audio'),
          ),
      ],
    );
  }

  static List<ReciterAyahAudio> ayahRecitations(Map<String, dynamic> data) => [
    for (final json in data.objects('reciters'))
      AyahAudioModel.fromJson(json).toEntity(),
  ];

  static MutashabihatOverview mutashabihatOverview(Map<String, dynamic> data) =>
      MutashabihatOverview(
        description: data.stringOr('description'),
        totalEntries: data.intOrNull('total_entries') ?? 0,
        totalPairs: data.intOrNull('total_pairs') ?? 0,
        surahsInvolved: data.intOrNull('surahs_involved') ?? 0,
        attribution: data.stringOr('attribution'),
      );

  static MutashabihEntry mutashabih(Map<String, dynamic> data) =>
      SimilarVerseModel(data).toEntry();

  static MutashabihatPage mutashabihatPage(Map<String, dynamic> data) =>
      MutashabihatPage(
        surah: data.integer('surah'),
        surahNameArabic: data.stringOr('surah_name_arabic'),
        total: data.intOrNull('total') ?? 0,
        page: data.intOrNull('page') ?? 1,
        totalPages: data.intOrNull('total_pages') ?? 1,
        entries: [
          for (final verse in data.objects('verses'))
            SimilarVerseModel(verse).toEntry(),
        ],
      );

  static List<TafsirSource> tafsirSources(Map<String, dynamic> data) => [
    for (final json in data.objects('tafasir'))
      TafsirSourceModel(json).toEntity(),
  ];

  /// One source (`tafsir: {...}`) or every source (`tafasir: [...]`).
  static List<AyahTafsir> ayahTafsir(Map<String, dynamic> data) {
    final verseKey = data.stringOr('verse_key');
    final sources = [
      if (data.objectOrNull('tafsir') case final single?) single,
      ...data.objects('tafasir'),
    ];
    return [
      for (final json in sources)
        if (TafsirSourceModel(json) case final model
            when (model.text ?? '').trim().isNotEmpty)
          AyahTafsir(
            verseKey: verseKey,
            source: model.toEntity(),
            text: model.text!.trim(),
          ),
    ];
  }

  static SurahTafsir surahTafsir(Map<String, dynamic> data) => SurahTafsir(
    surah: data.integer('surah'),
    source: TafsirSourceModel(data.object('tafsir')).toEntity(),
    verses: [
      for (final verse in data.objects('verses'))
        (
          ayah: verse.integer('ayah'),
          verseKey: verse.stringOr('verse_key'),
          text: verse.stringOr('text').trim(),
        ),
    ],
  );
}
