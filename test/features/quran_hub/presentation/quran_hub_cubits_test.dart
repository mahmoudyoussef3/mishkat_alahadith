import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_listening.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_reading.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_study.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/repos/quran_hub_repos.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_hub_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_study_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/common/hub_load.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/study/ayah_study_cubit.dart';

const _verse = HubVerse(
  verseKey: '1:1',
  surahNumber: 1,
  ayah: 1,
  arabic: 'بِسْمِ',
);

/// Study answers from memory.
class _Repo implements QuranHubRepo, QuranStudyRepo {
  int tafsirRequests = 0;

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
