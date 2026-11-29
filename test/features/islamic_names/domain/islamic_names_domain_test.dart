import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/islamic_name.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/name_origins.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/names_page.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/usecases/get_islamic_names_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/usecases/get_random_islamic_name_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/usecases/search_islamic_names_use_case.dart';

import '../names_test_fixtures.dart';

void main() {
  late FakeIslamicNamesRepo repo;

  setUp(() {
    repo =
        FakeIslamicNamesRepo()
          ..onGetNames =
              (({gender, origin, page = 1}) async =>
                  ApiResult.success(testPage(const [])))
          ..onSearch =
              ((_) async => const ApiResult.success(NamesSearchResult.empty))
          ..onRandom = ((_) async => ApiResult.success(testName(1)));
  });

  group('IslamicName', () {
    test('splits the root into its letters', () {
      const name = IslamicName(
        id: 1,
        name: 'Muhammad',
        arabic: 'مُحَمَّد',
        gender: NameGender.male,
        meaning: 'Praised',
        origin: 'Arabic',
        root: 'ح م د',
      );

      expect(name.rootLetters, ['ح', 'م', 'د']);
    });

    test('splits a compound origin into its parts', () {
      expect(testName(1, origin: 'Hebrew/Arabic').originParts, [
        'Hebrew',
        'Arabic',
      ]);
    });
  });

  group('NameOrigins', () {
    test('offers the known origins before any name is seen', () {
      expect(NameOrigins.withSeen(const []), NameOrigins.known);
    });

    test('adds an origin it did not know, once', () {
      final origins = NameOrigins.withSeen([
        testName(1, origin: 'Turkish/Arabic'),
        testName(2, origin: 'Turkish'),
      ]);

      expect(origins.where((origin) => origin == 'Turkish'), hasLength(1));
      expect(origins.last, 'Turkish');
    });

    test('keeps the origins already offered', () {
      final origins = NameOrigins.withSeen(const [], offered: ['Turkish']);

      expect(origins, contains('Turkish'));
    });
  });

  group('GetIslamicNamesUseCase', () {
    test('asks for pages of 40', () async {
      await GetIslamicNamesUseCase(repo)(page: 3);

      expect(repo.namesCalls.single.limit, GetIslamicNamesUseCase.pageSize);
      expect(repo.namesCalls.single.page, 3);
    });

    test('lists every name for unisex', () async {
      await GetIslamicNamesUseCase(repo)(gender: NameGender.unisex);

      expect(repo.namesCalls.single.gender, isNull);
    });
  });

  group('GetRandomIslamicNameUseCase', () {
    test('picks from every name for unisex', () async {
      await GetRandomIslamicNameUseCase(repo)(gender: NameGender.unisex);

      expect(repo.randomCalls.single, isNull);
    });

    test('passes a boy or girl filter on', () async {
      await GetRandomIslamicNameUseCase(repo)(gender: NameGender.female);

      expect(repo.randomCalls.single, NameGender.female);
    });
  });

  group('SearchIslamicNamesUseCase', () {
    test('refuses a single letter', () {
      expect(SearchIslamicNamesUseCase(repo).canSearch(' a '), isFalse);
    });

    test('accepts two letters', () {
      expect(SearchIslamicNamesUseCase(repo).canSearch('nu'), isTrue);
    });

    test('does not ask for a query it refuses', () async {
      final result = await SearchIslamicNamesUseCase(repo)('a');

      expect((result as ApiSuccess<NamesSearchResult>).data.isEmpty, isTrue);
      expect(repo.searchCalls, isEmpty);
    });

    test('sends the trimmed query with the largest limit', () async {
      await SearchIslamicNamesUseCase(repo)('  light ');

      expect(repo.searchCalls.single, (query: 'light', limit: 50));
    });
  });
}
