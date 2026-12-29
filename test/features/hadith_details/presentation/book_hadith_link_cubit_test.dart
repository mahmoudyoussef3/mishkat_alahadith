import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/domain/entities/chapter_hadith.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/ahadith/domain/entities/chapter_ahadith_page.dart';
import 'package:mishkat_almasabih/features/ahadith/domain/entities/local_book_hadith.dart';
import 'package:mishkat_almasabih/features/ahadith/domain/repos/ahadith_repo.dart';
import 'package:mishkat_almasabih/features/hadith_details/domain/usecases/get_book_hadith_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_details/presentation/logic/book_hadith_link/book_hadith_link_cubit.dart';
import 'package:mishkat_almasabih/features/navigation/domain/entities/hadith_navigation.dart';
import 'package:mishkat_almasabih/features/navigation/domain/repos/navigation_repo.dart';

/// Serves hadith 9 of every chapter, and counts the requests.
class _ChapterRepo implements AhadithRepo {
  int calls = 0;

  @override
  Future<ApiResult<ChapterAhadithPage>> getAhadithPage({
    required String bookSlug,
    required int chapterId,
    required int page,
    required int paginate,
  }) async {
    calls++;
    return const ApiResult.success(
      ChapterAhadithPage(
        ahadith: [ChapterHadith(hadithNumber: '9', hadithArabic: 'نص 9')],
        totalPages: 1,
        total: 1,
      ),
    );
  }

  @override
  Future<CachedChapterAhadith?> getCachedAhadith({
    required String bookSlug,
    required int chapterId,
  }) async => null;

  @override
  Future<void> cacheAhadith({
    required String bookSlug,
    required int chapterId,
    required List<ChapterHadith> ahadith,
    required int lastLoadedPage,
    required int totalCount,
  }) async {}

  @override
  Future<ApiResult<List<LocalBookHadith>>> getLocalAhadith({
    required String bookSlug,
    required int chapterId,
  }) async => const ApiResult.success([]);

  @override
  Future<ApiResult<List<LocalBookHadith>>> getArbainAhadith({
    required String bookSlug,
    required int chapterId,
  }) async => const ApiResult.success([]);
}

/// A local book of hadiths 1 and 2, and counts the requests.
class _LocalBookRepo implements NavigationRepo {
  int calls = 0;

  @override
  Future<ApiResult<HadithNavigation>> getLocalNavigation({
    required String hadithNumber,
    required String bookSlug,
  }) async {
    calls++;
    return ApiResult.success(switch (hadithNumber) {
      '1' => const HadithNavigation(
        nextHadith: NavigationHadithRef(id: '2', title: 'نص 2'),
      ),
      _ => const HadithNavigation(
        prevHadith: NavigationHadithRef(id: '1', title: 'نص 1'),
      ),
    });
  }

  @override
  Future<HadithNavigation?> getCachedNavigation({
    required String hadithNumber,
    required String bookSlug,
    required String chapterNumber,
  }) async => null;

  @override
  Future<ApiResult<HadithNavigation>> getNavigation({
    required String hadithNumber,
    required String bookSlug,
    required String chapterNumber,
  }) async => const ApiResult.failure(UnexpectedFailure());
}

void main() {
  late _ChapterRepo chapters;
  late _LocalBookRepo localBooks;
  late BookHadithLinkCubit cubit;

  setUp(() {
    chapters = _ChapterRepo();
    localBooks = _LocalBookRepo();
    cubit = BookHadithLinkCubit(GetBookHadithUseCase(chapters, localBooks));
  });

  tearDown(() => cubit.close());

  test('looks a server book hadith up in its chapter', () async {
    await cubit.load(
      bookSlug: 'sahih-bukhari',
      chapterNumber: '2',
      hadithNumber: '9',
    );

    expect(
      cubit.state,
      isA<BookHadithLinkLoaded>()
          .having((s) => s.hadith.text, 'text', 'نص 9')
          .having((s) => s.hadith.isLocal, 'isLocal', isFalse),
    );
    expect(localBooks.calls, 0);
  });

  test('reads a local book hadith through its neighbours', () async {
    await cubit.load(
      bookSlug: 'riyad_assalihin',
      chapterNumber: '1',
      hadithNumber: '2',
    );

    expect(
      cubit.state,
      isA<BookHadithLinkLoaded>()
          .having((s) => s.hadith.text, 'text', 'نص 2')
          .having((s) => s.hadith.isLocal, 'isLocal', isTrue),
    );
    expect(chapters.calls, 0);
  });

  test('shows why a hadith could not be found', () async {
    await cubit.load(
      bookSlug: 'sahih-bukhari',
      chapterNumber: '2',
      hadithNumber: '404',
    );

    expect(
      cubit.state,
      isA<BookHadithLinkError>().having(
        (s) => s.message,
        'message',
        FailureMessages.hadithNotFound,
      ),
    );
  });
}
