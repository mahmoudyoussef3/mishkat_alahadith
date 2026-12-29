import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/ahadith/domain/repos/ahadith_repo.dart';
import 'package:mishkat_almasabih/features/navigation/domain/entities/hadith_navigation.dart';
import 'package:mishkat_almasabih/features/navigation/domain/repos/navigation_repo.dart';

import '../entities/book_hadith.dart';

/// Finds a hadith of a library book from what its shared link carries.
///
/// The server has no request for one book hadith, so a hadith of a book read
/// from the server is looked up in its chapter, and one of a local book is
/// read from its neighbours, whose navigation names it with its text.
class GetBookHadithUseCase {
  final AhadithRepo _ahadithRepo;
  final NavigationRepo _navigationRepo;

  GetBookHadithUseCase(this._ahadithRepo, this._navigationRepo);

  static const int _pageSize = 100;

  /// Stops a chapter that never ends from being read forever.
  static const int _maxPages = 50;

  static const ApiResult<BookHadith> _notFound = ApiResult.failure(
    ServerFailure(FailureMessages.hadithNotFound),
  );

  Future<ApiResult<BookHadith>> call({
    required String bookSlug,
    required String chapterNumber,
    required String hadithNumber,
    required bool isLocal,
  }) =>
      isLocal
          ? _fromLocalBook(bookSlug, chapterNumber, hadithNumber)
          : _fromChapter(bookSlug, chapterNumber, hadithNumber);

  Future<ApiResult<BookHadith>> _fromChapter(
    String bookSlug,
    String chapterNumber,
    String hadithNumber,
  ) async {
    final chapterId = int.tryParse(chapterNumber);
    if (chapterId == null) return _notFound;

    for (var page = 1; page <= _maxPages; page++) {
      final result = await _ahadithRepo.getAhadithPage(
        bookSlug: bookSlug,
        chapterId: chapterId,
        page: page,
        paginate: _pageSize,
      );
      switch (result) {
        case ApiFailure(:final failure):
          return ApiResult.failure(failure);
        case ApiSuccess(:final data):
          for (final hadith in data.ahadith) {
            if (hadith.hadithNumber?.trim() != hadithNumber) continue;
            return ApiResult.success(
              BookHadith(
                bookSlug: bookSlug,
                chapterNumber: chapterNumber,
                hadithNumber: hadithNumber,
                text: hadith.hadithArabic ?? '',
                isLocal: false,
                bookName: hadith.book?.bookName,
                authorDeath: hadith.book?.writerDeath,
                chapterName: hadith.chapter?.chapterArabic,
                grade: hadith.status,
              ),
            );
          }
          if (data.ahadith.isEmpty || page >= data.totalPages) {
            return _notFound;
          }
      }
    }
    return _notFound;
  }

  Future<ApiResult<BookHadith>> _fromLocalBook(
    String bookSlug,
    String chapterNumber,
    String hadithNumber,
  ) async {
    final HadithNavigation around;
    switch (await _navigationRepo.getLocalNavigation(
      hadithNumber: hadithNumber,
      bookSlug: bookSlug,
    )) {
      case ApiFailure(:final failure):
        return ApiResult.failure(failure);
      case ApiSuccess(:final data):
        around = data;
    }

    final text =
        await _textFromNeighbour(
          bookSlug,
          hadithNumber,
          neighbourId: around.prevHadith?.id,
          back: (navigation) => navigation.nextHadith,
        ) ??
        await _textFromNeighbour(
          bookSlug,
          hadithNumber,
          neighbourId: around.nextHadith?.id,
          back: (navigation) => navigation.prevHadith,
        );

    return switch (text) {
      null => _notFound,
      ApiFailure(:final failure) => ApiResult.failure(failure),
      ApiSuccess(:final data) => ApiResult.success(
        BookHadith(
          bookSlug: bookSlug,
          chapterNumber: chapterNumber,
          hadithNumber: hadithNumber,
          text: data,
          isLocal: true,
          bookName: around.bookName,
        ),
      ),
    };
  }

  /// The text of [hadithNumber] as the navigation of its neighbour
  /// [neighbourId] names it through [back], or null when that neighbour does
  /// not lead back to it.
  Future<ApiResult<String>?> _textFromNeighbour(
    String bookSlug,
    String hadithNumber, {
    required String? neighbourId,
    required NavigationHadithRef? Function(HadithNavigation) back,
  }) async {
    if (neighbourId == null || neighbourId.isEmpty) return null;
    final result = await _navigationRepo.getLocalNavigation(
      hadithNumber: neighbourId,
      bookSlug: bookSlug,
    );
    return switch (result) {
      ApiFailure(:final failure) => ApiResult.failure(failure),
      ApiSuccess(:final data) => switch (back(data)) {
        NavigationHadithRef(:final id, :final title?) when id == hadithNumber =>
          ApiResult.success(title),
        _ => null,
      },
    };
  }
}
