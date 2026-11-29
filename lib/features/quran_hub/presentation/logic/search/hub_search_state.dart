part of 'hub_search_cubit.dart';

@immutable
sealed class HubSearchState {
  final String query;

  /// Null when every translation is searched.
  final QuranTranslation? translation;

  const HubSearchState({required this.query, required this.translation});
}

/// Nothing searched yet: the query is too short.
final class HubSearchIdle extends HubSearchState {
  const HubSearchIdle({required super.query, required super.translation});
}

final class HubSearchLoading extends HubSearchState {
  const HubSearchLoading({required super.query, required super.translation});
}

final class HubSearchResultsState extends HubSearchState {
  final List<HubSearchHit> hits;

  const HubSearchResultsState({
    required super.query,
    required super.translation,
    required this.hits,
  });
}

final class HubSearchFailure extends HubSearchState {
  final String message;

  const HubSearchFailure({
    required super.query,
    required super.translation,
    required this.message,
  });
}
