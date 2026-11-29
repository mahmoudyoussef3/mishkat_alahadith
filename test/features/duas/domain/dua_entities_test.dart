import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua_category.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua_category_duas.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua_collection.dart';

import '../duas_fakes.dart';

void main() {
  group('DuaCollection.groupByCategory', () {
    test('groups the duas in the order of the categories', () {
      final collection = DuaCollection(
        total: 3,
        categories: const [morning, sleep],
        duas: [dua(14, category: 'sleep'), dua(1), dua(2)],
      );

      final groups = collection.groupByCategory();

      expect(groups.map((g) => g.category.id), ['morning', 'sleep']);
      expect(groups.first.duas.map((d) => d.id), [1, 2]);
      expect(groups.last.duas.map((d) => d.id), [14]);
    });

    test('leaves out a category with no duas', () {
      final collection = DuaCollection(
        total: 1,
        categories: const [morning, sleep],
        duas: [dua(1)],
      );

      expect(collection.groupByCategory().map((g) => g.category.id), [
        'morning',
      ]);
    });

    test('gathers duas of an unlisted category last, under its id', () {
      final collection = DuaCollection(
        total: 2,
        categories: const [morning],
        duas: [dua(99, category: 'eid'), dua(1)],
      );

      final groups = collection.groupByCategory();

      expect(groups.last.category, const DuaCategory(id: 'eid', name: 'eid', count: 1));
      expect(groups.last.duas.single.id, 99);
    });
  });

  test('DuaCategoryDuas.empty names the category and holds no duas', () {
    final empty = DuaCategoryDuas.empty('nope');

    expect(empty.isEmpty, isTrue);
    expect(empty.total, 0);
    expect(empty.category.id, 'nope');
  });

  test('two duas with the same id are the same dua', () {
    expect(dua(5, arabic: 'أ'), dua(5, arabic: 'ب'));
    expect(dua(5), isNot(dua(6)));
  });
}
