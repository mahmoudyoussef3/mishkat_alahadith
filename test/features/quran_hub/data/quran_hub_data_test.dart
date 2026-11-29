import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_client.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/datasources/quran_hub_preferences_local_datasource.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/datasources/quran_hub_remote_datasource.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/mappers/quran_hub_mappers.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/repos/quran_hub_preferences_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/repos/quran_hub_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/repos/quran_study_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_catalog.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_listening.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_reading.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_study.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/networking/ummah_api/ummah_api_test_doubles.dart';

// Trimmed copies of real UmmahAPI answers (the envelope's `data`).

Map<String, dynamic> _surahsJson() => {
  'total': 1,
  'surahs': [
    {
      'number': 2,
      'name_arabic': 'البقرة',
      'name_english': 'Al-Baqarah',
      'name_complex': 'Al-Baqarah',
      'name_translation': 'The Cow',
      'revelation_place': 'madinah',
      'revelation_order': 87,
      'bismillah_pre': true,
      'verses_count': 286,
      'pages': [2, 49],
    },
  ],
};

Map<String, dynamic> _surahReadingJson() => {
  'surah': {
    'number': 1,
    'name_arabic': 'الفاتحة',
    'name_english': 'Al-Fatihah',
    'name_translation': 'The Opener',
    'revelation_place': 'makkah',
    'revelation_order': 5,
    'verses_count': 7,
    'bismillah_pre': false,
  },
  'verses': [
    {
      'verse_key': '1:1',
      'ayah': 1,
      'arabic': 'بِسْمِ <tajweed class=ham_wasl>ٱ</tajweed>للَّهِ',
      'transliteration': 'Bismi Allahi',
      'translation': 'In the name of Allāh',
      'translation_source': 'sahih_international',
      'audio': {
        'reciter_id': 1,
        'ayah_audio': 'https://everyayah.com/data/Alafasy_128kbps/001001.mp3',
      },
    },
  ],
};

Map<String, dynamic> _surahAudioJson() => {
  'surah': {'number': 1, 'name_arabic': 'الفاتحة', 'name_english': 'Al-Fatihah'},
  'reciter': {
    'id': 1,
    'name': 'Mishary Rashid Alafasy',
    'name_arabic': 'مشاري راشد العفاسي',
    'style': 'Murattal',
  },
  'full_surah_audio':
      'https://download.quranicaudio.com/quran/mishaari_raashid_al_3afaasee/001.mp3',
  'ayah_by_ayah': [
    {
      'verse_key': '1:1',
      'ayah': 1,
      'audio_url': 'https://everyayah.com/data/Alafasy_128kbps/001001.mp3',
    },
  ],
};

Map<String, dynamic> _wordsJson() => {
  'surah': 1,
  'ayah': 1,
  'verse_key': '1:1',
  'words': [
    {
      'position': 1,
      'arabic': 'بِسْمِ',
      'transliteration': {'text': "bis'mi", 'language_name': 'english'},
      'translation': 'In (the) name',
      'type': 'word',
    },
    {'position': 5, 'arabic': '١', 'type': 'end'},
  ],
};

Map<String, dynamic> _mutashabihJson() => {
  'verse_key': '2:2',
  'surah': 2,
  'ayah': 2,
  'surah_name_arabic': 'البقرة',
  'surah_name_english': 'Al-Baqarah',
  'arabic': 'ذَٰلِكَ ٱلْكِتَـٰبُ',
  'translation': 'This is the Book',
  'similar_verses': [
    {
      'verse_key': '27:2',
      'surah': 27,
      'ayah': 2,
      'surah_name_arabic': 'النمل',
      'surah_name_english': 'An-Naml',
      'arabic': 'هُدًى وَبُشْرَىٰ',
      'translation': 'As guidance',
    },
  ],
};

Map<String, dynamic> _tafsirAllJson() => {
  'verse_key': '1:1',
  'tafasir': [
    {
      'key': 'muyassar',
      'name': 'Tafsir Muyassar',
      'language': 'arabic',
      'author': 'Ministry of Islamic Affairs',
      'text': 'أبتدئ قراءة القرآن باسم الله',
    },
    {'key': 'maarif', 'name': 'Maarif', 'language': 'english', 'text': '  '},
  ],
};

/// Answers from memory, or the error a test sets.
class _FakeRemote implements QuranHubRemoteDataSource {
  Object? error;
  int calls = 0;

  Future<Map<String, dynamic>> _answer(Map<String, dynamic> json) async {
    calls++;
    final error = this.error;
    if (error != null) throw error;
    return json;
  }

  @override
  Future<Map<String, dynamic>> surahs() => _answer(_surahsJson());

  @override
  Future<Map<String, dynamic>> surahAudio(int surah, {int? reciterId}) =>
      _answer(_surahAudioJson());

  @override
  Future<Map<String, dynamic>> mutashabihatOfAyah(int surah, int ayah) =>
      _answer(_mutashabihJson());

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  group('QuranHubParsers', () {
    test('reads the surah catalogue', () {
      final surah = QuranHubParsers.surahs(_surahsJson()).single;

      expect(surah.nameArabic, 'البقرة');
      expect(surah.revelationPlace, RevelationPlace.madinah);
      expect((surah.startPage, surah.endPage), (2, 49));
      expect(surah.versesCount, 286);
    });

    test('refuses a catalogue with no surahs', () {
      expect(
        () => QuranHubParsers.surahs({'surahs': []}),
        throwsFormatException,
      );
    });

    test('reads a surah with one translation and its verse audio', () {
      final reading = QuranHubParsers.surahReading(
        _surahReadingJson(),
        script: QuranScript.tajweed,
        translation: QuranTranslation.sahihInternational,
        reciterId: 1,
      );
      final verse = reading.verses.single;

      expect(reading.surah.number, 1);
      expect(verse.surahNumber, 1);
      expect(verse.translationIn(QuranTranslation.sahihInternational),
          'In the name of Allāh');
      expect(verse.audioUrl, endsWith('001001.mp3'));
    });

    test('reads a reciter\'s surah audio, whole and ayah by ayah', () {
      final audio = QuranHubParsers.surahAudio(_surahAudioJson());

      expect(audio.reciter.nameArabic, 'مشاري راشد العفاسي');
      expect(audio.fullSurahUrl, endsWith('/001.mp3'));
      expect(audio.ayahs.single.ayah, 1);
    });

    test('reads the words of an ayah, leaving out the end marker', () {
      final words = QuranHubParsers.ayahWords(_wordsJson());

      expect(words.words.single.transliteration, "bis'mi");
      expect(words.words.single.translation, 'In (the) name');
    });

    test('reads a verse and the verses similar to it', () {
      final entry = QuranHubParsers.mutashabih(_mutashabihJson());

      expect(entry.verse.verseKey, '2:2');
      expect(entry.similar.single.surahNameArabic, 'النمل');
    });

    test('reads every source of a tafsir, skipping empty ones', () {
      final tafsir = QuranHubParsers.ayahTafsir(_tafsirAllJson());

      expect(tafsir.single.source.key, 'muyassar');
      expect(tafsir.single.source.isArabic, isTrue);
    });
  });

  group('QuranHubRepoImpl', () {
    late _FakeRemote remote;
    late QuranHubRepoImpl repo;

    setUp(() {
      remote = _FakeRemote();
      repo = QuranHubRepoImpl(remote, inMemoryFetcher());
    });

    test('serves the surahs from the device after the first read', () async {
      await repo.getSurahs();
      final second = await repo.getSurahs();

      expect((second as ApiSuccess<List<HubSurah>>).data.single.number, 2);
      expect(remote.calls, 1);
    });

    test('serves kept surah audio when offline', () async {
      final cache = InMemoryUmmahApiCache(
        now: () => DateTime(2026),
      );
      final fetcher = inMemoryFetcher(cache: cache);
      final offlineRepo = QuranHubRepoImpl(remote, fetcher);
      await offlineRepo.getSurahAudio(1, 1);
      cache.now = () => DateTime(2027);
      remote.error = offlineError();

      final result = await offlineRepo.getSurahAudio(1, 1);

      expect(result, isA<ApiSuccess<Object?>>());
    });

    test('passes on a refusal', () async {
      remote.error = statusError(400);

      final result = await repo.getSurahs();

      expect(
        (result as ApiFailure<List<HubSurah>>).failure,
        isA<ServerFailure>(),
      );
    });
  });

  group('QuranStudyRepoImpl', () {
    test('reads 404 as no similar verses', () async {
      final remote = _FakeRemote()..error = statusError(404);
      final repo = QuranStudyRepoImpl(remote, inMemoryFetcher());

      final result = await repo.getAyahMutashabihat(1, 1);

      expect((result as ApiSuccess<MutashabihEntry?>).data, isNull);
    });

    test('reads similar verses when known', () async {
      final repo = QuranStudyRepoImpl(_FakeRemote(), inMemoryFetcher());

      final result = await repo.getAyahMutashabihat(2, 2);

      expect(
        (result as ApiSuccess<MutashabihEntry?>).data?.similar.length,
        1,
      );
    });
  });

  group('QuranHubPreferencesRepoImpl', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    QuranHubPreferencesRepoImpl repo() =>
        QuranHubPreferencesRepoImpl(QuranHubPreferencesLocalDataSource());

    test('reads the defaults when nothing was kept', () async {
      final result = await repo().getListenPreferences();

      expect(
        (result as ApiSuccess<ListenPreferences>).data,
        ListenPreferences.defaults,
      );
    });

    test('keeps the listening preferences', () async {
      const preferences = ListenPreferences(
        reciterId: 5,
        mode: ListenMode.ayahByAyah,
        speed: ListenSpeed.faster,
        repeat: ListenRepeat.all,
        shuffle: true,
        favoriteSurahs: [18, 67],
        last: ListenHistory(surahNumber: 36, reciterId: 5),
      );

      await repo().saveListenPreferences(preferences);
      final result = await repo().getListenPreferences();

      expect((result as ApiSuccess<ListenPreferences>).data, preferences);
    });

    test('keeps the reading preferences', () async {
      const preferences = ReadingPreferences(
        script: QuranScript.indopak,
        translation: QuranTranslation.urdu,
        showTransliteration: true,
        arabicScale: 1.2,
      );

      await repo().saveReadingPreferences(preferences);
      final result = await repo().getReadingPreferences();

      expect((result as ApiSuccess<ReadingPreferences>).data, preferences);
    });

    test('reads damaged values as defaults', () async {
      SharedPreferences.setMockInitialValues({
        QuranHubPreferencesLocalDataSource.listenKey:
            '{"reciterId":"x","mode":"nope","favorites":[0,500,"a",7]}',
      });

      final result = await repo().getListenPreferences();
      final data = (result as ApiSuccess<ListenPreferences>).data;

      expect(data.reciterId, ListenPreferences.defaultReciterId);
      expect(data.mode, ListenMode.surah);
      expect(data.favoriteSurahs, [7]);
    });
  });

  test('the remote datasource refuses a surah out of range', () {
    final remote = QuranHubRemoteDataSource(
      UmmahApiClient.create(FakeNetworkInfo()),
    );

    expect(
      () => remote.surah(115, script: 'uthmani', translation: 'pickthall'),
      throwsArgumentError,
    );
  });
}
