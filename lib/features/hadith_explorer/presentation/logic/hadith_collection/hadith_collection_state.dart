part of 'hadith_collection_cubit.dart';

@immutable
sealed class HadithCollectionState {
  const HadithCollectionState();
}

final class HadithCollectionLoading extends HadithCollectionState {
  const HadithCollectionLoading();
}

/// The collection has no hadiths to show.
final class HadithCollectionEmpty extends HadithCollectionState {
  const HadithCollectionEmpty();
}

final class HadithCollectionFailure extends HadithCollectionState {
  final String message;

  const HadithCollectionFailure(this.message);
}

/// The pages read so far, in order.
final class HadithCollectionLoaded extends HadithCollectionState {
  final String collection;
  final String collectionName;
  final List<UmmahHadith> hadiths;

  /// The last page read, from 1.
  final int page;
  final int totalPages;

  /// Hadiths in the whole collection; null when the service does not say.
  final int? total;

  /// Whether the next page is being read.
  final bool isLoadingMore;

  /// Why the next page could not be read; null when it could.
  final String? loadMoreError;

  const HadithCollectionLoaded({
    required this.collection,
    required this.collectionName,
    required this.hadiths,
    required this.page,
    required this.totalPages,
    required this.total,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  /// The state of [first], the collection's first page.
  factory HadithCollectionLoaded.first(HadithPage first) =>
      HadithCollectionLoaded(
        collection: first.collection,
        collectionName: first.collectionName,
        hadiths: first.hadiths,
        page: first.page,
        totalPages: first.hasMore ? first.totalPages : first.page,
        total: first.total,
      );

  bool get hasMore => page < totalPages;

  HadithCollectionLoaded loadingMore() => _copy(isLoadingMore: true);

  HadithCollectionLoaded loadMoreFailed(String message) =>
      _copy(loadMoreError: message);

  /// With [next] read after the pages so far; a hadith already shown is
  /// not repeated.
  HadithCollectionLoaded append(HadithPage next) {
    final shown = {for (final hadith in hadiths) hadith.id};
    return HadithCollectionLoaded(
      collection: collection,
      collectionName: collectionName,
      hadiths: [
        ...hadiths,
        for (final hadith in next.hadiths)
          if (!shown.contains(hadith.id)) hadith,
      ],
      page: next.page,
      totalPages: next.hasMore ? next.totalPages : next.page,
      total: next.total,
    );
  }

  HadithCollectionLoaded _copy({
    bool isLoadingMore = false,
    String? loadMoreError,
  }) => HadithCollectionLoaded(
    collection: collection,
    collectionName: collectionName,
    hadiths: hadiths,
    page: page,
    totalPages: totalPages,
    total: total,
    isLoadingMore: isLoadingMore,
    loadMoreError: loadMoreError,
  );
}
