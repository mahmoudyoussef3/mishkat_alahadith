/// A category the duas are grouped in, such as the morning adhkar.
class DuaCategory {
  /// Its key, such as `after_prayer`.
  final String id;

  /// Its English name, such as "After Prayer".
  final String name;

  /// Its English description.
  final String description;

  /// How many duas it holds; null where the answer does not say.
  final int? count;

  const DuaCategory({
    required this.id,
    required this.name,
    this.description = '',
    this.count,
  });

  @override
  bool operator ==(Object other) =>
      other is DuaCategory &&
      other.id == id &&
      other.name == name &&
      other.description == description &&
      other.count == count;

  @override
  int get hashCode => Object.hash(id, name, description, count);
}
