import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran/domain/repos/quran_search_history_repo.dart';

class QuranSearchHistoryUseCase {
  const QuranSearchHistoryUseCase(this._repo);

  final QuranSearchHistoryRepo _repo;

  Future<ApiResult<List<String>>> read(QuranSearchScope scope) =>
      _repo.read(scope);

  Future<ApiResult<List<String>>> record(
    QuranSearchScope scope,
    String query,
  ) => _repo.record(scope, query);

  Future<ApiResult<List<String>>> clear(QuranSearchScope scope) =>
      _repo.clear(scope);
}
