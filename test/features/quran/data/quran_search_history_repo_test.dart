import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran/data/repos/quran_search_history_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran/domain/repos/quran_search_history_repo.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('keeps the ten most recent distinct queries in order', () async {
    final repo = QuranSearchHistoryRepoImpl();
    const scope = QuranSearchScope.verseText;

    await Future.wait([
      for (var i = 0; i < 12; i++) repo.record(scope, 'query $i'),
      repo.record(scope, 'query 5'),
    ]);

    final result = await QuranSearchHistoryRepoImpl().read(scope);
    expect((result as ApiSuccess<List<String>>).data, [
      'query 5',
      'query 11',
      'query 10',
      'query 9',
      'query 8',
      'query 7',
      'query 6',
      'query 4',
      'query 3',
      'query 2',
    ]);
  });

  test('clearing verse history preserves tafsir history', () async {
    final repo = QuranSearchHistoryRepoImpl();
    await repo.record(QuranSearchScope.verseText, 'الصبر');
    await repo.record(QuranSearchScope.tafsir, 'الصبر');
    await repo.clear(QuranSearchScope.verseText);

    final verses = await repo.read(QuranSearchScope.verseText);
    final tafsir = await repo.read(QuranSearchScope.tafsir);
    expect((verses as ApiSuccess<List<String>>).data, isEmpty);
    expect((tafsir as ApiSuccess<List<String>>).data, ['الصبر']);
  });
}
