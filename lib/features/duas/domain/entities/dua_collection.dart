import 'dua.dart';
import 'dua_category.dart';

/// The duas of one category, in their listed order.
class DuaGroup {
  final DuaCategory category;
  final List<Dua> duas;

  const DuaGroup({required this.category, required this.duas});
}

/// Every dua, with the categories they are listed under.
class DuaCollection {
  final int total;
  final List<DuaCategory> categories;
  final List<Dua> duas;

  const DuaCollection({
    required this.total,
    required this.categories,
    required this.duas,
  });

  /// The duas under each category, in the categories' order. A category
  /// with no duas is left out; duas of a category that is not listed are
  /// gathered after the rest, under their category id.
  List<DuaGroup> groupByCategory() {
    final byCategory = <String, List<Dua>>{};
    for (final dua in duas) {
      (byCategory[dua.categoryId] ??= []).add(dua);
    }

    final groups = <DuaGroup>[];
    for (final category in categories) {
      final members = byCategory.remove(category.id);
      if (members == null) continue;
      groups.add(DuaGroup(category: category, duas: members));
    }
    for (final MapEntry(key: id, value: members) in byCategory.entries) {
      groups.add(
        DuaGroup(
          category: DuaCategory(id: id, name: id, count: members.length),
          duas: members,
        ),
      );
    }
    return groups;
  }
}
