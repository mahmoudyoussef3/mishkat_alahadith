import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_catalog.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_listening.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_study.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/repos/quran_hub_repos.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/services/listen_queue.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/services/surah_filter.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/services/tajweed_markup.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_hub_preferences_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_listen_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_study_use_cases.dart';

import '../quran_hub_fakes.dart';

HubSurah _surah(int number, String arabic, String english) => HubSurah(
  number: number,
  nameArabic: arabic,
  nameEnglish: english,
  nameComplex: english,
  revelationPlace: RevelationPlace.makkah,
  revelationOrder: number,
  versesCount: 7,
  startPage: 1,
  endPage: 1,
  bismillahPre: true,
);

class _TafsirRepo implements QuranStudyRepo {
  @override
  Future<ApiResult<List<TafsirSource>>> getTafsirSources() async =>
      const ApiResult.success([
        TafsirSource(
          key: 'ibn_kathir',
          name: 'Ibn Kathir',
          language: 'english',
          author: '',
        ),
        TafsirSource(
          key: 'muyassar',
          name: 'Muyassar',
          language: 'arabic',
          author: '',
        ),
      ]);

  @override
  Future<ApiResult<List<AyahTafsir>>> getAyahTafsir(
    int surah,
    int ayah, {
    String? sourceKey,
  }) async => const ApiResult.success([
    AyahTafsir(
      verseKey: '1:1',
      source: TafsirSource(
        key: 'ibn_kathir',
        name: 'Ibn Kathir',
        language: 'english',
        author: '',
      ),
      text: 'In the name of Allah',
    ),
    AyahTafsir(
      verseKey: '1:1',
      source: TafsirSource(
        key: 'muyassar',
        name: 'Muyassar',
        language: 'arabic',
        author: '',
      ),
      text: 'أبتدئ قراءة القرآن باسم الله',
    ),
  ]);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  group('TajweedMarkup', () {
    test('splits verse markup into plain and ruled runs', () {
      final runs = TajweedMarkup.parse(
        'بِسْمِ <tajweed class=ham_wasl>ٱ</tajweed>للَّهِ',
      );

      expect(runs, const [
        TajweedRun('بِسْمِ '),
        TajweedRun('ٱ', 'ham_wasl'),
        TajweedRun('للَّهِ'),
      ]);
    });

    test('reads mushaf page markup with quoted classes', () {
      final runs = TajweedMarkup.parse('<rule class="madda_normal">ـٰ</rule>');

      expect(runs, const [TajweedRun('ـٰ', 'madda_normal')]);
    });

    test('drops the ayah-number marker of a verse', () {
      final runs = TajweedMarkup.parseVerse(
        'قُلْ <tajweed class=end>١</tajweed>',
      );

      expect(runs, const [TajweedRun('قُلْ ')]);
    });

    test('strips every tag', () {
      expect(
        TajweedMarkup.strip('<tajweed class=ghunnah>نّ</tajweed>ا'),
        'نّا',
      );
    });

    test('groups the API rule classes into families', () {
      expect(TajweedMarkup.familyOf('ikhafa_shafawi'), TajweedFamily.ikhfa);
      expect(TajweedMarkup.familyOf('qalaqah'), TajweedFamily.qalqalah);
      expect(TajweedMarkup.familyOf('slnt'), TajweedFamily.silent);
      expect(TajweedMarkup.familyOf('madda_obligatory'), TajweedFamily.madd);
      expect(TajweedMarkup.familyOf('idgham_wo_ghunnah'), TajweedFamily.idgham);
      expect(TajweedMarkup.familyOf(null), TajweedFamily.none);
    });
  });

  group('ListenQueue', () {
    final queue = ListenQueue.of([1, 2, 3], start: 2);

    test('starts on the surah asked for', () {
      expect(queue.current, 2);
    });

    test('moves on after a surah ends with repeat off', () {
      expect(queue.afterCompletion(ListenRepeat.off)?.current, 3);
    });

    test('stops after the last surah with repeat off', () {
      final last = ListenQueue.of([1, 2, 3], start: 3);

      expect(last.afterCompletion(ListenRepeat.off), isNull);
    });

    test('wraps to the first surah with repeat all', () {
      final last = ListenQueue.of([1, 2, 3], start: 3);

      expect(last.afterCompletion(ListenRepeat.all)?.current, 1);
    });

    test('replays the same surah with repeat one', () {
      expect(queue.afterCompletion(ListenRepeat.one)?.current, 2);
    });

    test('has no surah before the first unless repeating all', () {
      final first = ListenQueue.of([1, 2, 3], start: 1);

      expect(first.previous(ListenRepeat.off), isNull);
      expect(first.previous(ListenRepeat.all)?.current, 3);
    });

    test('shuffles the rest after the surah asked for', () {
      final shuffled = ListenQueue.of(
        [1, 2, 3, 4, 5],
        start: 3,
        shuffle: true,
        random: Random(7),
      );

      expect(shuffled.current, 3);
      expect(shuffled.surahs.toSet(), {1, 2, 3, 4, 5});
    });

    test('drops numbers that are not surahs and duplicates', () {
      final cleaned = ListenQueue.of([0, 2, 2, 115, 4], start: 2);

      expect(cleaned.surahs, [2, 4]);
    });
  });

  group('filterSurahs', () {
    final surahs = [
      _surah(1, 'الفاتحة', 'Al-Fatihah'),
      _surah(36, 'يس', 'Ya-Sin'),
    ];

    test('matches the Arabic name without harakat or hamza forms', () {
      expect(filterSurahs(surahs, 'الفاتحه').map((s) => s.number), [1]);
    });

    test('matches the number in Arabic digits', () {
      expect(filterSurahs(surahs, '٣٦').map((s) => s.number), [36]);
    });

    test('matches the English name', () {
      expect(filterSurahs(surahs, 'fatihah').map((s) => s.number), [1]);
    });
  });

  group('ListenTracksOf', () {
    test('queues the whole-surah file in surah mode', () {
      final built = ListenTracksOf.build(surahAudio(2), ListenMode.surah);

      expect(built.tracks.single.url, 'https://audio.test/1/2.mp3');
      expect(built.tracks.single.ayah, isNull);
    });

    test('queues each ayah and starts at the one asked for', () {
      final built = ListenTracksOf.build(
        surahAudio(2),
        ListenMode.ayahByAyah,
        fromAyah: 3,
      );

      expect(built.tracks.map((t) => t.ayah), [1, 2, 3]);
      expect(built.startIndex, 2);
    });
  });

  test('tafsir sources keep only the Arabic ones', () async {
    final result = await GetTafsirSourcesUseCase(_TafsirRepo())();

    expect((result as ApiSuccess<List<TafsirSource>>).data.map((s) => s.key), [
      'muyassar',
    ]);
  });

  test('an ayah\'s tafsir keeps only the Arabic sources', () async {
    final result = await GetAyahTafsirUseCase(_TafsirRepo())(1, 1);

    expect(
      (result as ApiSuccess<List<AyahTafsir>>).data.map((t) => t.source.key),
      ['muyassar'],
    );
  });

  group('ToggleFavoriteSurahUseCase', () {
    test('adds a surah to the front of the favourites and keeps it', () async {
      final prefs = FakeHubPreferencesRepo(
        listen: const ListenPreferences(favoriteSurahs: [18]),
      );

      final result = await ToggleFavoriteSurahUseCase(prefs)(prefs.listen, 67);

      expect((result as ApiSuccess<ListenPreferences>).data.favoriteSurahs, [
        67,
        18,
      ]);
      expect(prefs.listen.favoriteSurahs, [67, 18]);
    });

    test('takes a favourite out', () async {
      final prefs = FakeHubPreferencesRepo(
        listen: const ListenPreferences(favoriteSurahs: [18, 67]),
      );

      final result = await ToggleFavoriteSurahUseCase(prefs)(prefs.listen, 18);

      expect((result as ApiSuccess<ListenPreferences>).data.favoriteSurahs, [
        67,
      ]);
    });

    test('fails when the change cannot be kept', () async {
      final prefs = FakeHubPreferencesRepo()..failSaves = true;

      final result = await ToggleFavoriteSurahUseCase(prefs)(prefs.listen, 1);

      expect(result, isA<ApiFailure<ListenPreferences>>());
    });
  });

  test('reading preferences keep the Arabic scale in range', () {
    const preferences = ReadingPreferences();

    expect(preferences.copyWith(arabicScale: 9).arabicScale, 1.6);
    expect(preferences.copyWith(arabicScale: 0.1).arabicScale, 0.8);
  });
}
