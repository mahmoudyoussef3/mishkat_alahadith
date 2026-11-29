import 'dart:async';

import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/data/datasources/asma_ul_husna_remote_datasource.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_daily_names.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_name.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_name_detail.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_random_name.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_search_results.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_ul_husna.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/repos/asma_ul_husna_repo.dart';

/// Ar-Rahman as UmmahAPI sends it.
const Map<String, dynamic> rahmanJson = {
  'number': 1,
  'arabic': 'الرَّحْمٰنُ',
  'transliteration': 'Ar-Rahman',
  'english': 'The Most Merciful',
  'meaning': 'The One who has plenty of mercy for the believers.',
};

/// Ar-Raheem as UmmahAPI sends it.
const Map<String, dynamic> raheemJson = {
  'number': 2,
  'arabic': 'الرَّحِيمُ',
  'transliteration': 'Ar-Raheem',
  'english': 'The Most Compassionate',
  'meaning': 'The One who has plenty of mercy for the believers.',
};

/// Answers each 99-Names endpoint with a canned `data` map, or throws
/// [error].
class FakeAsmaRemoteDataSource implements AsmaUlHusnaRemoteDataSource {
  Map<String, dynamic> all = {
    'names': [rahmanJson, raheemJson],
    'total_count': 99,
    'arabic_title': 'أسماء الله الحسنى',
    'english_title': 'The 99 Beautiful Names of Allah',
    'description': 'The 99 names (attributes) of Allah',
    'hadith': 'Allah has ninety-nine names. (Bukhari and Muslim)',
  };
  Map<String, dynamic> name = {
    'name': rahmanJson,
    'context': {'position': '1 of 99'},
  };
  Map<String, dynamic> random = {
    'name': raheemJson,
    'context': {
      'randomly_selected': true,
      'dhikr_suggestion': 'Recite "سُبْحَانَ الرَّحِيمُ" - Glory be to The Most Compassionate',
    },
  };
  Map<String, dynamic> search = {
    'query': 'mercy',
    'results': [rahmanJson, raheemJson],
    'count': 2,
  };
  Map<String, dynamic> daily = {
    'day_number': 1,
    'day_name': 'Monday',
    'names': [rahmanJson, raheemJson],
    'count': 2,
    'suggestion': 'Recite these 2 names today',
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
  Future<Map<String, dynamic>> getAllNames() => _answer('all', all);

  @override
  Future<Map<String, dynamic>> getName(int number) =>
      _answer('name:$number', name);

  @override
  Future<Map<String, dynamic>> getRandomName() => _answer('random', random);

  @override
  Future<Map<String, dynamic>> searchNames(String query) =>
      _answer('search:$query', search);

  @override
  Future<Map<String, dynamic>> getDailyNames(int day) =>
      _answer('daily:$day', daily);
}

AsmaName asmaName(int number, {String arabic = 'اسم', String english = ''}) =>
    AsmaName(
      number: number,
      arabic: arabic,
      transliteration: 'Name $number',
      english: english.isEmpty ? 'The Name $number' : english,
      meaning: 'Meaning $number',
    );

/// [AsmaUlHusnaRepo] answering from fields the test sets; a [failure]
/// answers every call with it, and [gate] holds the name call until
/// completed.
class FakeAsmaRepo implements AsmaUlHusnaRepo {
  List<AsmaName> names = [
    asmaName(1, arabic: 'الرَّحْمٰنُ'),
    asmaName(2, arabic: 'الرَّحِيمُ'),
    asmaName(3, arabic: 'المَلِكُ'),
    asmaName(99, arabic: 'الصَّبُورُ'),
  ];
  Failure? failure;
  int randomNumber = 1;
  Completer<void>? gate;

  int allCalls = 0;
  final List<String> searches = [];
  final List<int> nameRequests = [];
  final List<int> dailyRequests = [];

  ApiResult<T> _answer<T>(T data) =>
      failure == null ? ApiResult.success(data) : ApiResult.failure(failure!);

  @override
  Future<ApiResult<AsmaUlHusna>> getAllNames() async {
    allCalls++;
    return _answer(
      AsmaUlHusna(
        names: names,
        arabicTitle: 'أسماء الله الحسنى',
        englishTitle: 'The 99 Beautiful Names of Allah',
        description: 'The 99 names',
        hadith: 'Allah has ninety-nine names.',
      ),
    );
  }

  @override
  Future<ApiResult<AsmaNameDetail>> getName(int number) async {
    nameRequests.add(number);
    await gate?.future;
    return _answer(AsmaNameDetail(name: asmaName(number)));
  }

  @override
  Future<ApiResult<AsmaRandomName>> getRandomName() async => _answer(
    AsmaRandomName(name: asmaName(randomNumber), dhikrSuggestion: 'Recite'),
  );

  @override
  Future<ApiResult<AsmaSearchResults>> searchNames(String query) async {
    searches.add(query);
    return _answer(AsmaSearchResults(query: query, names: [asmaName(1)]));
  }

  @override
  Future<ApiResult<AsmaDailyNames>> getDailyNames(int day) async {
    dailyRequests.add(day);
    return _answer(
      AsmaDailyNames(day: day, names: [asmaName(1), asmaName(2)]),
    );
  }
}
