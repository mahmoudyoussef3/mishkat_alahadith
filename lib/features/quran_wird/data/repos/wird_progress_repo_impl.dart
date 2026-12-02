import 'package:mishkat_almasabih/core/networking/api_error_handler.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../domain/entities/wird_day.dart';
import '../../domain/entities/wird_goals.dart';
import '../../domain/repos/wird_progress_repo.dart';
import '../datasources/wird_progress_local_datasource.dart';
import '../models/wird_day_model.dart';

class WirdProgressRepoImpl implements WirdProgressRepo {
  final WirdProgressLocalDataSource _local;

  WirdProgressRepoImpl(this._local);

  @override
  Stream<void> get changes => _local.changes;

  @override
  Future<ApiResult<WirdGoals>> getGoals() => guardApiCall(() async {
    final stored = await _local.getGoals();
    final listening = stored.listeningMinutes;
    final reading = stored.readingPages;
    if (listening == null || reading == null) return WirdGoals.defaults;
    return WirdGoals.clamped(
      listeningMinutes: listening,
      readingPages: reading,
    );
  });

  @override
  Future<ApiResult<void>> saveGoals(WirdGoals goals) => guardApiCall(
    () => _local.saveGoals(
      listeningMinutes: goals.listeningMinutes,
      readingPages: goals.readingPages,
    ),
  );

  @override
  Future<ApiResult<List<WirdDay>>> getDays() => guardApiCall(() async {
    final stored = await _local.getDays();
    return [
      for (final MapEntry(:key, :value) in stored.entries)
        if (_parseKey(key) case final date?) value.toEntity(date),
    ];
  });

  @override
  Future<ApiResult<void>> updateDay(
    DateTime date,
    WirdDay Function(WirdDay current) change,
  ) {
    final day = WirdDay.dateOnly(date);
    return guardApiCall(
      () => _local.updateDay(
        WirdDay.keyOf(day),
        (current) => WirdDayModel.fromEntity(
          change(current?.toEntity(day) ?? WirdDay.empty(day)),
        ),
      ),
    );
  }

  /// «2026-12-01» as a local date; null when it is not one.
  static DateTime? _parseKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return null;
    return DateTime(year, month, day);
  }
}
