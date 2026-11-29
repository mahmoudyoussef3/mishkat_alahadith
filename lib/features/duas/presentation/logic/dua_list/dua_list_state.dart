part of 'dua_list_cubit.dart';

@immutable
sealed class DuaListState {
  const DuaListState();
}

final class DuaListLoading extends DuaListState {
  const DuaListLoading();
}

final class DuaListLoaded extends DuaListState {
  /// One group for a category; every category's group for all duas.
  final List<DuaGroup> groups;

  const DuaListLoaded(this.groups);

  int get total => groups.fold(0, (sum, group) => sum + group.duas.length);
}

final class DuaListEmpty extends DuaListState {
  const DuaListEmpty();
}

final class DuaListFailure extends DuaListState {
  final String message;

  const DuaListFailure(this.message);
}
