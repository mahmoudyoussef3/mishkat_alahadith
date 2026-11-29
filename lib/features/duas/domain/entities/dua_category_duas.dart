import 'dua.dart';
import 'dua_category.dart';

/// The duas listed under one category.
class DuaCategoryDuas {
  final DuaCategory category;
  final int total;
  final List<Dua> duas;

  const DuaCategoryDuas({
    required this.category,
    required this.total,
    required this.duas,
  });

  /// A category the service does not know: no duas under it.
  factory DuaCategoryDuas.empty(String categoryId) => DuaCategoryDuas(
    category: DuaCategory(id: categoryId, name: categoryId, count: 0),
    total: 0,
    duas: const [],
  );

  bool get isEmpty => duas.isEmpty;
}
