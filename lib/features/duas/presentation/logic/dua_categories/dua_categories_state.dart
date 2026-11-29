part of 'dua_categories_cubit.dart';

@immutable
sealed class DuaCategoriesState {
  const DuaCategoriesState();
}

final class DuaCategoriesLoading extends DuaCategoriesState {
  const DuaCategoriesLoading();
}

final class DuaCategoriesLoaded extends DuaCategoriesState {
  final List<DuaCategory> categories;

  const DuaCategoriesLoaded(this.categories);

  /// How many duas the categories hold together.
  int get totalDuas =>
      categories.fold(0, (sum, category) => sum + (category.count ?? 0));
}

final class DuaCategoriesEmpty extends DuaCategoriesState {
  const DuaCategoriesEmpty();
}

final class DuaCategoriesFailure extends DuaCategoriesState {
  final String message;

  const DuaCategoriesFailure(this.message);
}
