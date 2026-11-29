import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_info.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/get_zakat_info_use_case.dart';

part 'zakat_guide_state.dart';

/// The zakat guide.
class ZakatGuideCubit extends Cubit<ZakatGuideState> {
  final GetZakatInfoUseCase _getInfo;

  /// Counts loads, so only the latest one is shown.
  int _loads = 0;

  ZakatGuideCubit(this._getInfo) : super(const ZakatGuideLoading());

  Future<void> load() async {
    final load = ++_loads;
    emit(const ZakatGuideLoading());
    final result = await _getInfo();
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) => ZakatGuideLoaded(data),
      ApiFailure(:final failure) => ZakatGuideFailure(failure.message),
    });
  }
}
