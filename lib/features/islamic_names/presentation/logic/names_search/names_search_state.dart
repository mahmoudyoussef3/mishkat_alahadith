part of 'names_search_cubit.dart';

@immutable
sealed class NamesSearchState {
  const NamesSearchState();
}

/// Nothing typed.
final class NamesSearchIdle extends NamesSearchState {
  const NamesSearchIdle();
}

/// Too little typed to search.
final class NamesSearchTooShort extends NamesSearchState {
  final String query;

  const NamesSearchTooShort(this.query);
}

final class NamesSearchLoading extends NamesSearchState {
  final String query;

  const NamesSearchLoading(this.query);
}

final class NamesSearchSuccess extends NamesSearchState {
  final String query;
  final NamesSearchResult result;

  const NamesSearchSuccess({required this.query, required this.result});
}

final class NamesSearchEmpty extends NamesSearchState {
  final String query;

  const NamesSearchEmpty(this.query);
}

final class NamesSearchFailure extends NamesSearchState {
  final String query;
  final String message;

  const NamesSearchFailure({required this.query, required this.message});
}
