import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/islamic_names/data/mappers/islamic_name_mapper.dart';
import 'package:mishkat_almasabih/features/islamic_names/data/models/islamic_name_model.dart';
import 'package:mishkat_almasabih/features/islamic_names/data/models/names_page_model.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/islamic_name.dart';

import '../names_test_fixtures.dart';

void main() {
  group('IslamicNameModel', () {
    test('reads every field of a name', () {
      final name = IslamicNameModel.fromJson(muhammadJson()).toEntity();

      expect(name.id, 1);
      expect(name.name, 'Muhammad');
      expect(name.arabic, 'مُحَمَّد');
      expect(name.gender, NameGender.male);
      expect(name.meaning, 'Praised, commendable');
      expect(name.origin, 'Arabic');
      expect(name.root, 'ح م د');
      expect(name.note, startsWith('The name of the Final Prophet'));
    });

    test('reads a null root as none', () {
      final name = IslamicNameModel.fromJson(yasminJson()).toEntity();

      expect(name.root, isNull);
      expect(name.rootLetters, isEmpty);
    });

    test('reads female and unisex genders', () {
      final female = IslamicNameModel.fromJson(yasminJson()).toEntity();
      final unisex =
          IslamicNameModel.fromJson({
            ...muhammadJson(),
            'gender': 'unisex',
          }).toEntity();

      expect(female.gender, NameGender.female);
      expect(unisex.gender, NameGender.unisex);
    });

    test('reads the entry a spelling belongs to', () {
      final name = IslamicNameModel.fromJson(nourJson()).toEntity();

      expect(name.variantOf, const NameRef(id: 110, name: 'Nur'));
      expect(name.variants, isEmpty);
    });

    test('reads the other spellings of a name', () {
      final name =
          IslamicNameModel.fromJson({
            ...muhammadJson(),
            'variants': [
              {'id': 80, 'name': 'Dawoud'},
            ],
          }).toEntity();

      expect(name.variants, [const NameRef(id: 80, name: 'Dawoud')]);
    });

    test('rejects a name without an id', () {
      expect(
        () => IslamicNameModel.fromJson({...muhammadJson()}..remove('id')),
        throwsFormatException,
      );
    });
  });

  group('NamesPageModel', () {
    test('reads the paging and the names', () {
      final page = NamesPageModel.fromJson(namesPageJson()).toEntity();

      expect(page.total, 210);
      expect(page.page, 1);
      expect(page.totalPages, 105);
      expect(page.names.map((name) => name.id), [1, 123]);
      expect(page.hasMore, isTrue);
    });

    test('has no more on the last page', () {
      final page =
          NamesPageModel.fromJson(
            namesPageJson(page: 105, totalPages: 105),
          ).toEntity();

      expect(page.hasMore, isFalse);
    });
  });

  group('NamesSearchModel', () {
    test('reads the results under "names" and the match count', () {
      final result = NamesSearchModel.fromJson(namesSearchJson()).toEntity();

      expect(result.totalMatches, 10);
      expect(result.names.map((name) => name.id), [165, 1]);
    });
  });
}
