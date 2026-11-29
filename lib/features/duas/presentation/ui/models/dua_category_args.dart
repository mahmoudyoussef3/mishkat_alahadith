/// Opens the duas of one category, or every dua grouped by category when
/// [categoryId] is null.
class DuaCategoryArgs {
  final String? categoryId;

  /// The service's English name of the category, shown for a category the
  /// app has no Arabic title for.
  final String? name;

  const DuaCategoryArgs({required this.categoryId, this.name});

  const DuaCategoryArgs.all() : categoryId = null, name = null;

  bool get isAll => categoryId == null;
}
