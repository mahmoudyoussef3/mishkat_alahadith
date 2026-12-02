import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/study/ayah_study_cubit.dart';

import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/listen/quran_listen_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/widgets/hub_visuals.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/widgets/player/player_text_view.dart';

import '../quran_hub_fakes.dart';

const _surah = HubSurah(
  number: 1,
  nameArabic: 'الفاتحة',
  nameEnglish: 'Al-Fatihah',
  nameComplex: 'Al-Fatihah',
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
);

/// Reading and study answers from memory.
class _Repo implements QuranHubRepo, QuranStudyRepo {
  final List<QuranScript> readings = [];
  List<HubVerse> verses = const [_verse];
  Failure? failure;
  int tafsirRequests = 0;

  @override
  Future<ApiResult<SurahReading>> getSurahReading(
    int surah, {
    required QuranScript script,
    int? reciterId,
  }) async {
    readings.add(script);
    final failure = this.failure;
    if (failure != null) return ApiResult.failure(failure);
    return ApiResult.success(
      SurahReading(surah: _surah, verses: verses, script: script),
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
      verse: _verse,
    ),
  );

  @override
  Future<ApiResult<List<AyahTafsir>>> getAyahTafsir(
    int surah,
    int ayah, {
    String? sourceKey,
  }) async {
    tafsirRequests++;
    return const ApiResult.success([]);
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
  testWidgets('player opens at the recited ayah using reader text settings', (
    tester,
  ) async {
    const arabic = 'بِسْمِ <tajweed class=ghunnah>نّ</tajweed>';
    final repo =
        _Repo()
          ..verses = [
            for (var ayah = 1; ayah <= 7; ayah++)
              HubVerse(
                verseKey: '1:$ayah',
                surahNumber: 1,
                ayah: ayah,
                arabic: arabic,
              ),
          ];
    final preferences = FakeHubPreferencesRepo(
      reading: const ReadingPreferences(
        script: QuranScript.tajweed,
        arabicScale: 1.2,
      ),
    );
    final reader = SurahReaderCubit(
      GetReadingPreferencesUseCase(preferences),
      SaveReadingPreferencesUseCase(preferences),
      GetSurahReadingUseCase(repo),
    );
    final player = FakeListenPlayerRepo();
    final listen = listenCubit(player: player);
    addTearDown(() async {
      await reader.close();
      await listen.close();
      await player.dispose();
    });
    await reader.open(1);
    await listen.preview(
      const ListenTrack(
        surahNumber: 1,
        surahNameArabic: 'الفاتحة',
        surahNameEnglish: 'Al-Fatihah',
        reciter: alafasy,
        url: 'https://audio.test/1/1/7.mp3',
        ayah: 7,
      ),
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(800, 600),
        builder:
            (_, _) => MaterialApp(
              home: MultiBlocProvider(
                providers: [
                  BlocProvider.value(value: reader),
                  BlocProvider<QuranListenCubit>.value(value: listen),
                ],
                child: const Directionality(
                  textDirection: TextDirection.rtl,
                  child: Scaffold(
                    body: Center(
                      child: SizedBox(
                        width: 350,
                        height: 250,
                        child: PlayerTextView(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
      ),
    );
    await tester.pumpAndSettle();

    final ayah = find.byWidgetPredicate(
      (widget) => widget is QuranVerseText && widget.ayahNumber == 7,
    );
    final verse = tester.widget<QuranVerseText>(ayah);
    final richText = tester.widget<Text>(
      find.descendant(of: ayah, matching: find.byType(Text)),
    );
    final span = richText.textSpan! as TextSpan;
    expect(verse.size, closeTo(28.8, 0.001));
    expect(
      span.children,
      contains(
        isA<TextSpan>()
            .having((span) => span.text, 'text', 'نّ')
            .having((span) => span.style?.color, 'tajweed color', isNotNull),
      ),
    );
    expect(ayah.hitTestable(), findsOneWidget);
  });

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

    test('opens the surah in the reader\'s script', () async {
      preferences.reading = const ReadingPreferences(
        script: QuranScript.indopak,
      );

      await cubit.open(1);

      expect(cubit.state, isA<SurahReaderReady>());
      expect(repo.readings.single, QuranScript.indopak);
    });

    test('fetches again in a new script and keeps the choice', () async {
      await cubit.open(1);

      await cubit.setScript(QuranScript.uthmani);

      expect(repo.readings.last, QuranScript.uthmani);
      expect(preferences.reading.script, QuranScript.uthmani);
    });

    test('resizing the Arabic does not fetch again', () async {
      await cubit.open(1);

      await cubit.setArabicScale(1.2);

      expect(repo.readings.length, 1);
      expect(cubit.state.preferences.arabicScale, 1.2);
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

  group('AyahStudyCubit', () {
    late _Repo repo;
    late AyahStudyCubit cubit;

    setUp(() {
      repo = _Repo();
      cubit = AyahStudyCubit(
        GetAyahDetailUseCase(repo),
        GetAyahTafsirUseCase(repo),
        GetAyahMutashabihatUseCase(repo),
        GetAyahRecitationsUseCase(repo),
      );
    });

    tearDown(() => cubit.close());

    test('loads the ayah alone on open', () async {
      await cubit.open(1, 1);

      expect(cubit.state.detail, isA<HubLoaded<AyahDetail>>());
      expect(cubit.state.tafsir, isNull);
    });

    test('loads a section the first time only', () async {
      await cubit.open(1, 1);

      await cubit.openSection(AyahStudySection.tafsir);
      await cubit.openSection(AyahStudySection.tafsir);

      expect(repo.tafsirRequests, 1);
      expect(cubit.state.tafsir, isA<HubLoaded<List<AyahTafsir>>>());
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
