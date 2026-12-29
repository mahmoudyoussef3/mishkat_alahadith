import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran/domain/repos/quran_search_history_repo.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QuranSearchHistoryRepoImpl implements QuranSearchHistoryRepo {
  static const _limit = 10;

  Future<void> _pending = Future<void>.value();

  @override
  Future<ApiResult<List<String>>> read(QuranSearchScope scope) =>
      _run(scope, (prefs, key) async => prefs.getStringList(key) ?? []);

  @override
  Future<ApiResult<List<String>>> record(
    QuranSearchScope scope,
    String query,
  ) => _run(scope, (prefs, key) async {
    final previous = prefs.getStringList(key) ?? [];
    final updated = [
      query,
      ...previous.where((entry) => entry != query).take(_limit - 1),
    ];
    if (!await prefs.setStringList(key, updated)) {
      throw StateError('Could not write Quran search history');
    }
    return updated;
  });

  @override
  Future<ApiResult<List<String>>> clear(QuranSearchScope scope) =>
      _run(scope, (prefs, key) async {
        if (!await prefs.remove(key)) {
          throw StateError('Could not clear Quran search history');
        }
        return [];
      });

  Future<ApiResult<List<String>>> _run(
    QuranSearchScope scope,
    Future<List<String>> Function(SharedPreferences prefs, String key)
    operation,
  ) {
    // Run reads and writes in order, even across instances of the screen.
    final result = _pending.then((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        final entries = await operation(
          prefs,
          'quran_search_history_${scope.name}',
        );
        return ApiResult.success(List<String>.unmodifiable(entries));
      } catch (_) {
        return const ApiResult<List<String>>.failure(
          CacheFailure('تعذّر تحديث سجل البحث'),
        );
      }
    });
    _pending = result.then<void>((_) {});
    return result;
  }
}
