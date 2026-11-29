part of 'asma_search_cubit.dart';

@immutable
sealed class AsmaSearchState {
  const AsmaSearchState();
}

/// Nothing typed yet, or too little to search on: the names home shows.
final class AsmaSearchIdle extends AsmaSearchState {
  const AsmaSearchIdle();
}

final class AsmaSearchLoading extends AsmaSearchState {
  final String query;

  const AsmaSearchLoading(this.query);
}

final class AsmaSearchSuccess extends AsmaSearchState {
  final AsmaSearchResults results;

  const AsmaSearchSuccess(this.results);
}

final class AsmaSearchEmpty extends AsmaSearchState {
  final String query;

  const AsmaSearchEmpty(this.query);
}

final class AsmaSearchFailure extends AsmaSearchState {
  final String query;
  final String message;

  const AsmaSearchFailure({required this.query, required this.message});
}
