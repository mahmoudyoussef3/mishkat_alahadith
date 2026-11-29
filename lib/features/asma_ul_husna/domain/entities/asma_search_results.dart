import 'asma_name.dart';

/// The names a search found.
class AsmaSearchResults {
  final String query;
  final List<AsmaName> names;

  const AsmaSearchResults({required this.query, required this.names});

  bool get isEmpty => names.isEmpty;
}
