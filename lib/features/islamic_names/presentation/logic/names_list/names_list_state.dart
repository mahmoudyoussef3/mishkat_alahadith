part of 'names_list_cubit.dart';

/// The gender and origin the list is filtered by; null is «all».
@immutable
class NamesFilter {
  final NameGender? gender;
  final String? origin;

  const NamesFilter({this.gender, this.origin});

  @override
  bool operator ==(Object other) =>
      other is NamesFilter && other.gender == gender && other.origin == origin;

  @override
  int get hashCode => Object.hash(gender, origin);
}

@immutable
sealed class NamesListState {
  final NamesFilter filter;

  /// The origins to offer as filters.
  final List<String> origins;

  const NamesListState({required this.filter, required this.origins});
}

final class NamesListLoading extends NamesListState {
  const NamesListLoading({required super.filter, required super.origins});
}

final class NamesListLoaded extends NamesListState {
  final List<IslamicName> names;

  /// Names matching the filter across every page.
  final int total;

  /// The last page loaded.
  final int page;
  final bool hasMore;

  /// Whether the next page is on its way.
  final bool loadingMore;

  /// Why the last next page failed, shown under the list with a retry.
  final String? loadMoreError;

  const NamesListLoaded({
    required super.filter,
    required super.origins,
    required this.names,
    required this.total,
    required this.page,
    required this.hasMore,
    this.loadingMore = false,
    this.loadMoreError,
  });

  NamesListLoaded copyWith({
    bool? loadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
  }) => NamesListLoaded(
    filter: filter,
    origins: origins,
    names: names,
    total: total,
    page: page,
    hasMore: hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    loadMoreError:
        clearLoadMoreError ? null : loadMoreError ?? this.loadMoreError,
  );
}

final class NamesListEmpty extends NamesListState {
  const NamesListEmpty({required super.filter, required super.origins});
}

final class NamesListFailure extends NamesListState {
  final String message;

  const NamesListFailure({
    required super.filter,
    required super.origins,
    required this.message,
  });
}
