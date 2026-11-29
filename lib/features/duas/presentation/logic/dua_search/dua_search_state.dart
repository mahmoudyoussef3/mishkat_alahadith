part of 'dua_search_cubit.dart';

@immutable
sealed class DuaSearchState {
  const DuaSearchState();
}

/// Nothing typed yet, or too little to search on.
final class DuaSearchIdle extends DuaSearchState {
  const DuaSearchIdle();
}

final class DuaSearchLoading extends DuaSearchState {
  final String query;

  const DuaSearchLoading(this.query);
}

final class DuaSearchSuccess extends DuaSearchState {
  final DuaSearchResults results;

  const DuaSearchSuccess(this.results);
}

final class DuaSearchEmpty extends DuaSearchState {
  final String query;

  const DuaSearchEmpty(this.query);
}

final class DuaSearchFailure extends DuaSearchState {
  final String query;
  final String message;

  const DuaSearchFailure({required this.query, required this.message});
}
