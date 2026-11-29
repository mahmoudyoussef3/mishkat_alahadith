import 'dua.dart';
import 'dua_category.dart';

/// One dua with the category it belongs to.
class DuaDetail {
  final Dua dua;
  final DuaCategory category;

  /// How many duas there are in all, where the answer says.
  final int? totalDuas;

  const DuaDetail({required this.dua, required this.category, this.totalDuas});
}
