import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/domain/entities/explained_hadith.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/usecases/fetch_daily_hadith_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/usecases/get_saved_daily_hadith_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/usecases/sync_daily_hadith_use_case.dart';

part 'daily_hadith_state.dart';

class DailyHadithCubit extends Cubit<DailyHadithState> {
  static const String _defaultHadithId = '65060';
  static const String _loadFailedMessage = 'تعذر تحميل حديث اليوم';

  final GetSavedDailyHadithUseCase _getSavedHadith;
  final FetchDailyHadithUseCase _fetchHadith;
  final SyncDailyHadithUseCase _syncDailyHadith;

  DailyHadithCubit(
    this._getSavedHadith,
    this._fetchHadith,
    this._syncDailyHadith,
  ) : super(DailyHadithInitial());

  /// Shows the hadith saved last at once, then today's once the day's
  /// hadith is settled. Offline, the saved one stays.
  Future<void> load() async {
    final cached = await _getSavedHadith();
    if (isClosed) return;
    emit(cached != null ? DailyHadithSuccess(cached) : DailyHadithLoading());

    final synced = await _syncDailyHadith();
    final today = await _getSavedHadith();
    if (isClosed) return;
    switch ((today, synced)) {
      case (final ExplainedHadith hadith, _):
        emit(DailyHadithSuccess(hadith));
      case (null, ApiFailure(failure: NetworkFailure(:final message))):
        emit(DailyHadithFailure(message));
      // Nothing saved yet and the random selection failed for another
      // reason: a fixed hadith from HadeethEnc rather than nothing.
      case (null, _):
        await _fetchFromServer(_defaultHadithId);
    }
  }

  Future<void> fetchById(String id) async {
    emit(DailyHadithLoading());
    await _fetchFromServer(id);
  }

  Future<void> _fetchFromServer(String id) async {
    final result = await _fetchHadith(id);
    result.when(
      success: (hadith) => emit(DailyHadithSuccess(hadith)),
      failure:
          (failure) => emit(
            DailyHadithFailure(
              failure is NetworkFailure ? failure.message : _loadFailedMessage,
            ),
          ),
    );
  }
}
