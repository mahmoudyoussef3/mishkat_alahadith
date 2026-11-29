import 'dua.dart';

/// The duas a search found.
class DuaSearchResults {
  final String query;
  final List<Dua> duas;

  const DuaSearchResults({required this.query, required this.duas});

  bool get isEmpty => duas.isEmpty;
}
