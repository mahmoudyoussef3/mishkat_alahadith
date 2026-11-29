import 'asma_name.dart';

/// One name with its place among all of them.
class AsmaNameDetail {
  final AsmaName name;

  /// How many names there are; 99.
  final int total;

  const AsmaNameDetail({required this.name, this.total = AsmaName.last});

  /// Whether a name comes before this one; the first has none.
  bool get hasPrevious => name.number > AsmaName.first;

  /// Whether a name comes after this one; the last has none.
  bool get hasNext => name.number < total;
}
