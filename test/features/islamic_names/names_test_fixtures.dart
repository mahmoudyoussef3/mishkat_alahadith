import 'dart:async';

import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/islamic_name.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/names_page.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/repos/islamic_names_repo.dart';

/// Trimmed from the real `/api/names/1` answer.
Map<String, dynamic> muhammadJson() => {
  'id': 1,
  'name': 'Muhammad',
  'arabic': 'مُحَمَّد',
  'gender': 'male',
  'meaning': 'Praised, commendable',
  'origin': 'Arabic',
  'root': 'ح م د',
  'note':
      'The name of the Final Prophet (ﷺ). Most common Islamic name worldwide.',
};

/// Trimmed from the real list: a name with no root and a compound origin.
Map<String, dynamic> yasminJson() => {
  'id': 123,
  'name': 'Yasmin',
  'arabic': 'يَاسَمِين',
  'gender': 'female',
  'meaning': 'Jasmine flower',
  'origin': 'Persian/Arabic',
  'root': null,
  'note': 'A fragrant flower widely cultivated across the Muslim world.',
};

/// Trimmed from the real list: a spelling of another entry.
Map<String, dynamic> nourJson() => {
  'id': 165,
  'name': 'Nour',
  'arabic': 'نُور',
  'gender': 'female',
  'meaning': 'Light, divine light, radiance',
  'origin': 'Arabic',
  'root': 'ن و ر',
  'note': 'Variant of Nur.',
  'variant_of': {'id': 110, 'name': 'Nur'},
};

/// The `data` of `/api/names`, as the real sample sends it.
Map<String, dynamic> namesPageJson({
  int page = 1,
  int totalPages = 105,
  int total = 210,
  List<Map<String, dynamic>>? names,
}) => {
  'total': total,
  'page': page,
  'limit': 2,
  'total_pages': totalPages,
  'filters': {'gender': null, 'origin': null},
  'names': names ?? [muhammadJson(), yasminJson()],
};

/// The `data` of `/api/names/search`.
Map<String, dynamic> namesSearchJson() => {
  'query': 'light',
  'results_count': 10,
  'limit': 2,
  'names': [nourJson(), muhammadJson()],
};

IslamicName testName(
  int id, {
  NameGender gender = NameGender.male,
  String origin = 'Arabic',
}) => IslamicName(
  id: id,
  name: 'Name$id',
  arabic: 'اسم$id',
  gender: gender,
  meaning: 'Meaning $id',
  origin: origin,
);

NamesPage testPage(
  List<IslamicName> names, {
  int page = 1,
  int totalPages = 1,
  int? total,
}) => NamesPage(
  total: total ?? names.length,
  page: page,
  limit: 40,
  totalPages: totalPages,
  names: names,
);

/// A repo answering from the handlers a test sets, recording each call.
class FakeIslamicNamesRepo implements IslamicNamesRepo {
  Future<ApiResult<NamesPage>> Function({
    NameGender? gender,
    String? origin,
    int page,
  })?
  onGetNames;
  Future<ApiResult<NamesSearchResult>> Function(String query)? onSearch;
  Future<ApiResult<IslamicName>> Function(NameGender? gender)? onRandom;
  Future<ApiResult<IslamicName>> Function(int id)? onGetName;

  final List<({NameGender? gender, String? origin, int page, int limit})>
  namesCalls = [];
  final List<({String query, int limit})> searchCalls = [];
  final List<NameGender?> randomCalls = [];
  final List<int> nameCalls = [];

  @override
  Future<ApiResult<NamesPage>> getNames({
    NameGender? gender,
    String? origin,
    int page = 1,
    int limit = 40,
  }) {
    namesCalls.add((gender: gender, origin: origin, page: page, limit: limit));
    return onGetNames!(gender: gender, origin: origin, page: page);
  }

  @override
  Future<ApiResult<NamesSearchResult>> searchNames(
    String query, {
    int limit = 50,
  }) {
    searchCalls.add((query: query, limit: limit));
    return onSearch!(query);
  }

  @override
  Future<ApiResult<IslamicName>> getRandomName({NameGender? gender}) {
    randomCalls.add(gender);
    return onRandom!(gender);
  }

  @override
  Future<ApiResult<IslamicName>> getName(int id) {
    nameCalls.add(id);
    return onGetName!(id);
  }
}

/// A future the test completes by hand, to hold an answer back.
class Held<T> {
  final Completer<T> _completer = Completer<T>();

  Future<T> get future => _completer.future;

  void complete(T value) => _completer.complete(value);
}
