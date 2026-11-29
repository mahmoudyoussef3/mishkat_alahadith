import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../domain/entities/ummah_api_status.dart';
import '../../domain/usecases/get_ummah_api_status_use_case.dart';

@immutable
sealed class UmmahApiStatusState {
  const UmmahApiStatusState();
}

final class UmmahApiStatusLoading extends UmmahApiStatusState {
  const UmmahApiStatusLoading();
}

final class UmmahApiStatusLoaded extends UmmahApiStatusState {
  final UmmahApiStatus status;

  const UmmahApiStatusLoaded(this.status);
}

final class UmmahApiStatusFailure extends UmmahApiStatusState {
  final String message;

  const UmmahApiStatusFailure(this.message);
}

class UmmahApiStatusCubit extends Cubit<UmmahApiStatusState> {
  final GetUmmahApiStatusUseCase _getStatus;
  int _loads = 0;

  UmmahApiStatusCubit(this._getStatus) : super(const UmmahApiStatusLoading());

  Future<void> load() async {
    final load = ++_loads;
    emit(const UmmahApiStatusLoading());
    final result = await _getStatus();
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) => UmmahApiStatusLoaded(data),
      ApiFailure(:final failure) => UmmahApiStatusFailure(failure.message),
    });
  }
}
