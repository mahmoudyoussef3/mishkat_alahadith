part of 'hadith_search_cubit.dart';

@immutable
sealed class HadithSearchState {
  /// The collection searched; null for all of them.
  final String? collection;

  const HadithSearchState({this.collection});
}

/// Nothing searched yet, or the query was cleared.
final class HadithSearchIdle extends HadithSearchState {
  const HadithSearchIdle({super.collection});
}

final class HadithSearchLoading extends HadithSearchState {
  final String query;

  const HadithSearchLoading({required this.query, super.collection});
}

final class HadithSearchLoaded extends HadithSearchState {
  final HadithSearchResult result;

  const HadithSearchLoaded(this.result, {super.collection});
}

/// The search found nothing.
final class HadithSearchEmpty extends HadithSearchState {
  final String query;

  const HadithSearchEmpty({required this.query, super.collection});
}

final class HadithSearchFailure extends HadithSearchState {
  final String message;
  final String query;

  const HadithSearchFailure(
    this.message, {
    required this.query,
    super.collection,
  });
}
