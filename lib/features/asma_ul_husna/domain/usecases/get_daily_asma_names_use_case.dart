import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/asma_daily_names.dart';
import '../repos/asma_ul_husna_repo.dart';

/// The names set for today: the service numbers the days 1 (Monday) to 7
/// (Sunday), as `DateTime.weekday` does.
class GetDailyAsmaNamesUseCase {
  final AsmaUlHusnaRepo _repo;
  final DateTime Function() _now;

  GetDailyAsmaNamesUseCase(this._repo, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  Future<ApiResult<AsmaDailyNames>> call() => _repo.getDailyNames(_now().weekday);
}
