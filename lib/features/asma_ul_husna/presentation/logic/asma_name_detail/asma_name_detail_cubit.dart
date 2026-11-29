import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_name_detail.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/get_asma_name_use_case.dart';

part 'asma_name_detail_state.dart';

/// One name, stepping to the one before or after it within 1–99.
class AsmaNameDetailCubit extends Cubit<AsmaNameDetailState> {
  /// The service refuses a number outside 1–99.
  static const String invalidNumberMessage =
      'رقم الاسم يجب أن يكون بين ١ و٩٩';

  final GetAsmaNameUseCase _getName;

  /// Counts loads, so only the latest one is shown.
  int _loads = 0;

  AsmaNameDetailCubit(this._getName) : super(const AsmaNameDetailLoading(1));

  Future<void> load(int number) async {
    final load = ++_loads;
    emit(
      AsmaNameDetailLoading(
        number,
        previous: switch (state) {
          AsmaNameDetailLoaded(:final detail) => detail,
          AsmaNameDetailLoading(:final previous) => previous,
          AsmaNameDetailFailure() => null,
        },
      ),
    );
    final result = await _getName(number);
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) => AsmaNameDetailLoaded(data),
      ApiFailure(failure: ServerFailure(statusCode: 400)) =>
        AsmaNameDetailFailure(number: number, message: invalidNumberMessage),
      ApiFailure(:final failure) => AsmaNameDetailFailure(
        number: number,
        message: failure.message,
      ),
    });
  }

  Future<void> retry() => load(switch (state) {
    AsmaNameDetailLoading(:final number) => number,
    AsmaNameDetailLoaded(:final detail) => detail.name.number,
    AsmaNameDetailFailure(:final number) => number,
  });

  /// The next name; nothing past the last.
  Future<void> showNext() async {
    if (state case AsmaNameDetailLoaded(:final detail) when detail.hasNext) {
      await load(detail.name.number + 1);
    }
  }

  /// The previous name; nothing before the first.
  Future<void> showPrevious() async {
    if (state case AsmaNameDetailLoaded(:final detail) when detail.hasPrevious) {
      await load(detail.name.number - 1);
    }
  }
}
