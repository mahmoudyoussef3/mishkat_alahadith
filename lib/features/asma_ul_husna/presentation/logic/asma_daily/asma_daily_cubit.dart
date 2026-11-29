import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_daily_names.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/get_daily_asma_names_use_case.dart';

part 'asma_daily_state.dart';

/// Today's names, so all 99 are recited over the week.
class AsmaDailyCubit extends Cubit<AsmaDailyState> {
  /// The service refuses a day outside 1–7.
  static const String invalidDayMessage = 'تعذّر تحديد أسماء اليوم';

  final GetDailyAsmaNamesUseCase _getDaily;

  /// Counts loads, so only the latest one is shown.
  int _loads = 0;

  AsmaDailyCubit(this._getDaily) : super(const AsmaDailyLoading());

  Future<void> load() async {
    final load = ++_loads;
    if (state is! AsmaDailyLoaded) emit(const AsmaDailyLoading());
    final result = await _getDaily();
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) when data.isEmpty => const AsmaDailyEmpty(),
      ApiSuccess(:final data) => AsmaDailyLoaded(data),
      ApiFailure(failure: ServerFailure(statusCode: 400)) =>
        const AsmaDailyFailure(invalidDayMessage),
      ApiFailure(:final failure) => AsmaDailyFailure(failure.message),
    });
  }
}
