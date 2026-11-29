import 'dart:async';

import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/duas/data/datasources/duas_remote_datasource.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua_category.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua_category_duas.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua_collection.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua_detail.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua_search_results.dart';
import 'package:mishkat_almasabih/features/duas/domain/repos/duas_repo.dart';

/// A dua's fields as UmmahAPI sends them, trimmed from the real samples.
Map<String, dynamic> duaJson(
  int id, {
  String category = 'morning',
  String title = 'Morning Remembrance',
  String arabic = 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ',
  int repeat = 1,
  String? reference = 'Sahih Muslim 2723',
  String? note,
  int? sameAs,
}) => {
  'id': id,
  'category': category,
  'title': title,
  'arabic': arabic,
  'transliteration': 'Asbahna wa asbahal-mulku lillah',
  'translation': 'We have reached the morning and the kingdom belongs to Allah.',
  'source': 'Sahih Muslim 4:2088',
  'repeat': repeat,
  'reference': reference,
  'authenticity_note': note,
  'same_as': sameAs,
};

Map<String, dynamic> categoryJson(
  String id, {
  String name = 'Morning Adhkar',
  int? count,
}) => {
  'id': id,
  'name': name,
  'description': 'Supplications for the morning',
  if (count != null) 'count': count,
};

/// Answers each dua endpoint with a canned `data` map, or throws [error].
class FakeDuasRemoteDataSource implements DuasRemoteDataSource {
  Map<String, dynamic> all = {
    'total': 3,
    'categories': [
      categoryJson('morning', count: 2),
      categoryJson('sleep', name: 'Sleep', count: 1),
    ],
    'duas': [
      duaJson(1),
      duaJson(2, title: 'Sayyid al-Istighfar'),
      duaJson(14, category: 'sleep', title: 'Before Sleeping'),
    ],
  };
  Map<String, dynamic> categories = {
    'total': 2,
    'categories': [
      categoryJson('morning', count: 7),
      categoryJson('sleep', name: 'Sleep', count: 6),
    ],
  };
  Map<String, dynamic> random = {
    ...duaJson(57, category: 'prayer', title: 'Dua Before Salam'),
    'category_info': categoryJson('prayer', name: 'During Prayer'),
    'total_duas': 127,
  };
  Map<String, dynamic> search = {
    'query': 'sleep',
    'results_count': 1,
    'results': [duaJson(14, category: 'sleep', title: 'Before Sleeping')],
  };
  Map<String, dynamic> category = {
    'category': categoryJson('morning'),
    'total': 2,
    'duas': [duaJson(1), duaJson(2)],
  };
  Map<String, dynamic> one = {
    ...duaJson(1),
    'category_info': categoryJson('morning'),
  };

  /// Thrown by every call while set.
  Object? error;
  final List<String> calls = [];

  Future<Map<String, dynamic>> _answer(
    String call,
    Map<String, dynamic> json,
  ) async {
    calls.add(call);
    final error = this.error;
    if (error != null) throw error;
    return json;
  }

  @override
  Future<Map<String, dynamic>> getAllDuas() => _answer('all', all);

  @override
  Future<Map<String, dynamic>> getCategories() =>
      _answer('categories', categories);

  @override
  Future<Map<String, dynamic>> getRandomDua() => _answer('random', random);

  @override
  Future<Map<String, dynamic>> searchDuas(String query) =>
      _answer('search:$query', search);

  @override
  Future<Map<String, dynamic>> getCategoryDuas(String categoryId) =>
      _answer('category:$categoryId', category);

  @override
  Future<Map<String, dynamic>> getDua(int id) => _answer('dua:$id', one);
}

Dua dua(int id, {String category = 'morning', String arabic = 'دعاء'}) => Dua(
  id: id,
  categoryId: category,
  title: 'Dua $id',
  arabic: arabic,
  transliteration: 'translit $id',
  translation: 'translation $id',
  source: 'Source $id',
);

const DuaCategory morning = DuaCategory(
  id: 'morning',
  name: 'Morning Adhkar',
  count: 3,
);
const DuaCategory sleep = DuaCategory(id: 'sleep', name: 'Sleep', count: 1);

/// [DuasRepo] answering from fields the test sets; a [failure] answers
/// every call with it, and [gate] holds the dua call until completed.
class FakeDuasRepo implements DuasRepo {
  DuaCollection collection = DuaCollection(
    total: 4,
    categories: const [morning, sleep],
    duas: [
      dua(1, arabic: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ'),
      dua(2, arabic: 'اللَّهُمَّ أَنْتَ رَبِّي'),
      dua(3, arabic: 'رَضِيتُ بِاللَّهِ رَبًّا'),
      dua(14, category: 'sleep', arabic: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا'),
    ],
  );
  List<DuaCategory> categories = const [morning, sleep];
  DuaSearchResults searchResults = DuaSearchResults(
    query: 'sleep',
    duas: [dua(14, category: 'sleep')],
  );
  Failure? failure;

  /// Fails only the category list, so a dua still shows without siblings.
  Failure? categoryFailure;
  int randomId = 57;
  Completer<void>? gate;

  int allCalls = 0;
  int randomCalls = 0;
  final List<String> searches = [];
  final List<String> categoryRequests = [];
  final List<int> duaRequests = [];

  ApiResult<T> _answer<T>(T data) =>
      failure == null ? ApiResult.success(data) : ApiResult.failure(failure!);

  @override
  Future<ApiResult<DuaCollection>> getAllDuas() async {
    allCalls++;
    return _answer(collection);
  }

  @override
  Future<ApiResult<List<DuaCategory>>> getCategories() async =>
      _answer(categories);

  @override
  Future<ApiResult<DuaDetail>> getRandomDua() async {
    randomCalls++;
    final id = randomId;
    return _answer(DuaDetail(dua: dua(id, category: 'prayer'), category: morning));
  }

  @override
  Future<ApiResult<DuaSearchResults>> searchDuas(String query) async {
    searches.add(query);
    return _answer(searchResults);
  }

  @override
  Future<ApiResult<DuaCategoryDuas>> getCategoryDuas(String categoryId) async {
    categoryRequests.add(categoryId);
    final categoryFailure = this.categoryFailure;
    if (categoryFailure != null) return ApiResult.failure(categoryFailure);
    final duas = [
      for (final dua in collection.duas)
        if (dua.categoryId == categoryId) dua,
    ];
    if (duas.isEmpty) return _answer(DuaCategoryDuas.empty(categoryId));
    return _answer(
      DuaCategoryDuas(
        category: collection.categories.firstWhere((c) => c.id == categoryId),
        total: duas.length,
        duas: duas,
      ),
    );
  }

  @override
  Future<ApiResult<DuaDetail?>> getDua(int id) async {
    duaRequests.add(id);
    await gate?.future;
    final found = collection.duas.where((dua) => dua.id == id).firstOrNull;
    if (found == null) return _answer<DuaDetail?>(null);
    return _answer<DuaDetail?>(
      DuaDetail(
        dua: found,
        category: collection.categories.firstWhere(
          (c) => c.id == found.categoryId,
        ),
      ),
    );
  }
}
