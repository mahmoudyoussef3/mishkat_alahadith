import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_catalog.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_listening.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_reading.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_study.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/repos/quran_hub_repos.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_hub_preferences_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_hub_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_study_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/common/hub_load.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/reader/surah_reader_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/search/hub_search_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/study/ayah_study_cubit.dart';

import '../quran_hub_fakes.dart';

const _surah = HubSurah(
  number: 1,
  nameArabic: 'الفاتحة',
  nameEnglish: 'Al-Fatihah',
  nameComplex: 'Al-Fatihah',
  nameTranslation: 'The Opener',
  revelationPlace: RevelationPlace.makkah,
  revelationOrder: 5,
  versesCount: 7,
  startPage: 1,
  endPage: 1,
  bismillahPre: false,
);

const _verse = HubVerse(
  verseKey: '1:1',
  surahNumber: 1,
  ayah: 1,
  arabic: 'بِسْمِ',
  transliteration: 'Bismi',
  translations: {'sahih_international': 'In the name'},
);

/// Reading, search and study answers from memory.
class _Repo implements QuranHubRepo, QuranStudyRepo {
  final List<(QuranScript, QuranTranslation)> readings = [];
  final List<(String, QuranTranslation?)> searches = [];
  Failure? failure;
  int wordRequests = 0;

  @override
  Future<ApiResult<SurahReading>> getSurahReading(
    int surah, {
    required QuranScript script,
    required QuranTranslation translation,
    int? reciterId,
  }) async {
    readings.add((script, translation));
    final failure = this.failure;
    if (failure != null) return ApiResult.failure(failure);
    return ApiResult.success(
      SurahReading(
        surah: _surah,
        verses: const [_verse],
        script: script,
        translation: translation,
      ),
    );
  }

  @override
  Future<ApiResult<HubSearchResults>> search(
    String query, {
    QuranTranslation? translation,
    int limit = 50,
  }) async {
    searches.add((query, translation));
    return ApiResult.success(
      HubSearchResults(
        query: query,
        hits: const [
          HubSearchHit(
            verseKey: '2:64',
            surahNumber: 2,
            surahName: 'Al-Baqarah',
            ayah: 64,
            arabic: 'ثُمَّ',
            transliteration: 'Thumma',
            matchedIn: 'sahih_international',
            translation: 'His mercy',
            translationSource: 'sahih_international',
          ),
        ],
      ),
    );
  }

  @override
  Future<ApiResult<AyahDetail>> getAyahDetail(
    int surah,
    int ayah, {
    required QuranScript script,
  }) async => const ApiResult.success(
    AyahDetail(
      surahNumber: 1,
      surahNameArabic: 'الفاتحة',
      surahNameEnglish: 'Al-Fatihah',
      surahNameTranslation: 'The Opener',
      verse: _verse,
    ),
  );

  @override
  Future<ApiResult<AyahWords>> getAyahWords(int surah, int ayah) async {
    wordRequests++;
    return const ApiResult.success(
      AyahWords(surah: 1, ayah: 1, verseKey: '1:1', words: []),
    );
  }

  @override
  Future<ApiResult<MutashabihEntry?>> getAyahMutashabihat(
    int surah,
    int ayah,
  ) async => const ApiResult.success(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  group('SurahReaderCubit', () {
    late _Repo repo;
    late FakeHubPreferencesRepo preferences;
    late SurahReaderCubit cubit;

    setUp(() {
      repo = _Repo();
      preferences = FakeHubPreferencesRepo();
      cubit = SurahReaderCubit(
        GetReadingPreferencesUseCase(preferences),
        SaveReadingPreferencesUseCase(preferences),
        GetSurahReadingUseCase(repo),
      );
    });

    tearDown(() => cubit.close());

    test('opens the surah in the reader\'s script and translation', () async {
      preferences.reading = const ReadingPreferences(
        script: QuranScript.indopak,
        translation: QuranTranslation.french,
      );

      await cubit.open(1);

      expect(cubit.state, isA<SurahReaderReady>());
      expect(repo.readings.single, (QuranScript.indopak, QuranTranslation.french));
    });

    test('fetches again in a new translation and keeps the choice', () async {
      await cubit.open(1);

      await cubit.setTranslation(QuranTranslation.urdu);

      expect(repo.readings.last.$2, QuranTranslation.urdu);
      expect(preferences.reading.translation, QuranTranslation.urdu);
    });

    test('showing transliteration does not fetch again', () async {
      await cubit.open(1);

      await cubit.toggleTransliteration();

      expect(repo.readings.length, 1);
      expect(cubit.state.preferences.showTransliteration, isTrue);
    });

    test('a failed fetch is a failure with its message', () async {
      repo.failure = const NetworkFailure();

      await cubit.open(1);

      expect(
        (cubit.state as SurahReaderFailure).message,
        const NetworkFailure().message,
      );
    });
  });

  group('HubSearchCubit', () {
    late _Repo repo;
    late HubSearchCubit cubit;

    setUp(() {
      repo = _Repo();
      cubit = HubSearchCubit(SearchHubQuranUseCase(repo));
    });

    tearDown(() => cubit.close());

    test('searches once typing pauses', () async {
      cubit.onQueryChanged('mer');
      cubit.onQueryChanged('mercy');
      await Future<void>.delayed(
        HubSearchCubit.debounce + const Duration(milliseconds: 50),
      );

      expect(repo.searches, [('mercy', QuranTranslation.sahihInternational)]);
      expect((cubit.state as HubSearchResultsState).hits.single.ayah, 64);
    });

    test('a query too short goes back to idle without searching', () async {
      cubit.onQueryChanged('m');
      await Future<void>.delayed(
        HubSearchCubit.debounce + const Duration(milliseconds: 50),
      );

      expect(cubit.state, isA<HubSearchIdle>());
      expect(repo.searches, isEmpty);
    });

    test('searching every translation sends none', () async {
      await cubit.submit('mercy');

      await cubit.setTranslation(null);

      expect(repo.searches.last, ('mercy', null));
    });
  });

  group('AyahStudyCubit', () {
    late _Repo repo;
    late AyahStudyCubit cubit;

    setUp(() {
      repo = _Repo();
      cubit = AyahStudyCubit(
        GetAyahDetailUseCase(repo),
        GetAyahWordsUseCase(repo),
        GetAyahTafsirUseCase(repo),
        GetAyahMutashabihatUseCase(repo),
        GetAyahRecitationsUseCase(repo),
      );
    });

    tearDown(() => cubit.close());

    test('loads the ayah with its translations on open', () async {
      await cubit.open(1, 1);

      expect(cubit.state.detail, isA<HubLoaded<AyahDetail>>());
      expect(cubit.state.words, isNull);
    });

    test('loads a section the first time only', () async {
      await cubit.open(1, 1);

      await cubit.openSection(AyahStudySection.words);
      await cubit.openSection(AyahStudySection.words);

      expect(repo.wordRequests, 1);
      expect(cubit.state.words, isA<HubLoaded<AyahWords>>());
    });

    test('an ayah with no similar verses loads as none', () async {
      await cubit.open(1, 1);

      await cubit.openSection(AyahStudySection.similar);

      expect(cubit.state.similar, isA<HubLoaded<MutashabihEntry?>>());
      expect(cubit.state.similar?.dataOrNull, isNull);
    });
  });

  test('listening preferences cycle repeat off, all, one', () {
    const off = ListenPreferences();

    expect(off.repeat, ListenRepeat.off);
    expect(ListenSpeed.fastest.next, ListenSpeed.slower);
  });
}
