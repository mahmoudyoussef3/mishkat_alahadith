import 'package:flutter/foundation.dart';
import 'package:mishkat_almasabih/core/domain/entities/explained_hadith.dart';
import 'package:mishkat_almasabih/core/networking/api_error_handler.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/networking/network_info.dart';
import 'package:mishkat_almasabih/core/data/datasources/hadeethenc_datasource.dart';
import 'package:mishkat_almasabih/features/random_ahadith/data/datasources/custom_api_service.dart';
import 'package:mishkat_almasabih/features/random_ahadith/data/mappers/random_ahadith_mapper.dart';

import '../../domain/entities/daily_hadith.dart';
import '../../domain/repos/daily_hadith_repo.dart';
import '../datasources/daily_hadith_local_datasource.dart';
import '../mappers/daily_hadith_mappers.dart';
import 'package:mishkat_almasabih/core/data/mappers/explained_hadith_mapper.dart';

class DailyHadithRepoImpl implements DailyHadithRepo {
  final HadeethEncDataSource _remote;
  final DailyHadithLocalDataSource _local;

  /// The app's own backend, for its random selection of hadiths.
  final CustomApiService _randomApi;

  final NetworkInfo? _networkInfo;

  DailyHadithRepoImpl(
    this._remote,
    this._local,
    this._randomApi, {
    NetworkInfo? networkInfo,
  }) : _networkInfo = networkInfo;

  @override
  Future<ExplainedHadith?> getSavedHadith() async {
    try {
      return (await _local.getHadith())?.toEntity();
    } catch (error) {
      debugPrint("❌ Error reading saved hadith: $error");
      return null;
    }
  }

  @override
  Future<ApiResult<ExplainedHadith>> fetchAndSaveHadith(String id) async {
    try {
      await _networkInfo?.ensureConnected();
      final model = await _remote.fetchHadith(id);
      await _local.saveHadith(model);
      debugPrint('✅ New hadith fetched and saved');
      return ApiResult.success(model.toEntity());
    } catch (error) {
      debugPrint("❌ Error fetching hadith: $error");
      return ApiResult.failure(ErrorHandler.toFailure(error));
    }
  }

  @override
  Future<ApiResult<List<ExplainedHadith>>> fetchRandomAhadith() =>
      guardApiCall(() async {
        await _networkInfo?.ensureConnected();
        return (await _randomApi.getRandomAhadith()).toEntities();
      });

  @override
  Future<ApiResult<List<DailyHadith>>> getPlannedDays() => guardApiCall(
    () async => [
      for (final day in await _local.getPlannedDays()) day.toEntity(),
    ],
  );

  @override
  Future<ApiResult<void>> savePlannedDays(List<DailyHadith> days) =>
      guardApiCall(
        () => _local.savePlannedDays([for (final day in days) day.toModel()]),
      );

  @override
  Future<ApiResult<void>> showAsToday(ExplainedHadith hadith) =>
      guardApiCall(() => _local.saveHadith(hadith.toDailyHadithModel()));
}
