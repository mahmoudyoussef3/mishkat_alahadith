import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/domain/entities/chapter_hadith.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/ahadith/domain/entities/chapter_ahadith_page.dart';
import 'package:mishkat_almasabih/features/ahadith/domain/entities/local_book_hadith.dart';
import 'package:mishkat_almasabih/features/ahadith/domain/repos/ahadith_repo.dart';
import 'package:mishkat_almasabih/features/hadith_details/domain/entities/book_hadith.dart';
import 'package:mishkat_almasabih/features/hadith_details/domain/usecases/get_book_hadith_use_case.dart';
import 'package:mishkat_almasabih/features/navigation/domain/entities/hadith_navigation.dart';
import 'package:mishkat_almasabih/features/navigation/domain/repos/navigation_repo.dart';

/// A chapter served in [pages], one list of hadith numbers per page.
class _ChapterRepo implements AhadithRepo {
  _ChapterRepo(this.pages);

  final List<List<String>> pages;
  Failure? failure;
  final requestedPages = <int>[];

  @override
  Future<ApiResult<ChapterAhadithPage>> getAhadithPage({
    required String bookSlug,
    required int chapterId,
    required int page,
    required int paginate,
  }) async {
    requestedPages.add(page);
    if (failure case final failure?) return ApiResult.failure(failure);
    final numbers = page <= pages.length ? pages[page - 1] : const <String>[];
    return ApiResult.success(
      ChapterAhadithPage(
        ahadith: [
          for (final number in numbers)
            ChapterHadith(
              hadithNumber: number,
              hadithArabic: 'نص $number',
              status: 'Sahih',
              book: const HadithSourceBook(
                bookName: 'Sahih Bukhari',
                writerDeath: '256 ھ',
              ),
              chapter: const HadithSourceChapter(chapterArabic: 'كتاب الإيمان'),
            ),
        ],
        totalPages: pages.length,
        total: pages.fold(0, (sum, page) => sum + page.length),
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

/// A local book of hadiths with ids [ids], in order, each navigation naming
/// its neighbours with their text.
class _LocalBookRepo implements NavigationRepo {
  _LocalBookRepo(this.ids);

  final List<String> ids;
  final failingIds = <String>{};

  NavigationHadithRef? _ref(int index) =>
      index < 0 || index >= ids.length
          ? null
          : NavigationHadithRef(id: ids[index], title: 'نص ${ids[index]}');

  @override
  Future<ApiResult<HadithNavigation>> getLocalNavigation({
    required String hadithNumber,
    required String bookSlug,
  }) async {
    if (failingIds.contains(hadithNumber)) {
      return const ApiResult.failure(NetworkFailure());
    }
    final index = ids.indexOf(hadithNumber);
    if (index == -1) return const ApiResult.failure(ServerFailure());
    return ApiResult.success(
      HadithNavigation(
        bookName: 'رياض الصالحين',
        prevHadith: _ref(index - 1),
        nextHadith: _ref(index + 1),
      ),
    );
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
  Future<ApiResult<BookHadith>> find(
    GetBookHadithUseCase useCase,
    String hadithNumber, {
    bool isLocal = false,
    String chapterNumber = '2',
  }) => useCase(
    bookSlug: 'sahih-bukhari',
    chapterNumber: chapterNumber,
    hadithNumber: hadithNumber,
    isLocal: isLocal,
  );

  BookHadith found(ApiResult<BookHadith> result) =>
      (result as ApiSuccess<BookHadith>).data;

  Failure failed(ApiResult<BookHadith> result) =>
      (result as ApiFailure<BookHadith>).failure;

  group('a book read from the server', () {
    test('finds a hadith on a later page of its chapter', () async {
      final chapter = _ChapterRepo([
        ['8', '9'],
        ['10', '11'],
      ]);
      final useCase = GetBookHadithUseCase(chapter, _LocalBookRepo([]));

      final hadith = found(await find(useCase, '11'));

      expect(hadith.text, 'نص 11');
      expect(chapter.requestedPages, [1, 2]);
    });

    test('keeps what the chapter says about the hadith', () async {
      final useCase = GetBookHadithUseCase(
        _ChapterRepo([
          ['9'],
        ]),
        _LocalBookRepo([]),
      );

      final hadith = found(await find(useCase, '9'));

      expect(hadith.bookName, 'Sahih Bukhari');
      expect(hadith.authorDeath, '256 ھ');
      expect(hadith.chapterName, 'كتاب الإيمان');
      expect(hadith.grade, 'Sahih');
      expect(hadith.chapterNumber, '2');
      expect(hadith.isLocal, isFalse);
    });

    test('reports a hadith that is not in its chapter', () async {
      final chapter = _ChapterRepo([
        ['8', '9'],
        ['10'],
      ]);
      final useCase = GetBookHadithUseCase(chapter, _LocalBookRepo([]));

      final failure = failed(await find(useCase, '99'));

      expect(failure.message, FailureMessages.hadithNotFound);
      expect(chapter.requestedPages, [1, 2]);
    });

    test('passes on a failure to load the chapter', () async {
      final chapter = _ChapterRepo([
        ['9'],
      ])..failure = const NetworkFailure();
      final useCase = GetBookHadithUseCase(chapter, _LocalBookRepo([]));

      expect(failed(await find(useCase, '9')), isA<NetworkFailure>());
    });

    test('reports a chapter that is not a number without asking', () async {
      final chapter = _ChapterRepo([
        ['9'],
      ]);
      final useCase = GetBookHadithUseCase(chapter, _LocalBookRepo([]));

      final failure = failed(await find(useCase, '9', chapterNumber: 'x'));

      expect(failure.message, FailureMessages.hadithNotFound);
      expect(chapter.requestedPages, isEmpty);
    });
  });

  group('a local book', () {
    test('reads the hadith through the one before it', () async {
      final useCase = GetBookHadithUseCase(
        _ChapterRepo([]),
        _LocalBookRepo(['41069', '41070', '41071']),
      );

      final hadith = found(await find(useCase, '41070', isLocal: true));

      expect(hadith.text, 'نص 41070');
      expect(hadith.bookName, 'رياض الصالحين');
      expect(hadith.isLocal, isTrue);
    });

    test('reads the first hadith through the one after it', () async {
      final useCase = GetBookHadithUseCase(
        _ChapterRepo([]),
        _LocalBookRepo(['40944', '40945']),
      );

      final hadith = found(await find(useCase, '40944', isLocal: true));

      expect(hadith.text, 'نص 40944');
    });

    test('reports a hadith with no neighbours', () async {
      final useCase = GetBookHadithUseCase(
        _ChapterRepo([]),
        _LocalBookRepo(['1']),
      );

      final failure = failed(await find(useCase, '1', isLocal: true));

      expect(failure.message, FailureMessages.hadithNotFound);
    });

    test('passes on a failure to load the hadith', () async {
      final useCase = GetBookHadithUseCase(
        _ChapterRepo([]),
        _LocalBookRepo(['1', '2'])..failingIds.add('2'),
      );

      expect(
        failed(await find(useCase, '2', isLocal: true)),
        isA<NetworkFailure>(),
      );
    });

    test('passes on a failure to load its neighbour', () async {
      final useCase = GetBookHadithUseCase(
        _ChapterRepo([]),
        _LocalBookRepo(['1', '2'])..failingIds.add('1'),
      );

      expect(
        failed(await find(useCase, '2', isLocal: true)),
        isA<NetworkFailure>(),
      );
    });
  });
}
