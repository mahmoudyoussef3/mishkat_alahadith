import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua_category.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/get_dua_categories_use_case.dart';

part 'dua_categories_state.dart';

/// The dua categories on the duas home.
class DuaCategoriesCubit extends Cubit<DuaCategoriesState> {
  final GetDuaCategoriesUseCase _getCategories;

  /// Counts loads, so only the latest one is shown.
  int _loads = 0;

  DuaCategoriesCubit(this._getCategories)
    : super(const DuaCategoriesLoading());

  /// Loads the categories; ones already shown stay while they reload.
  Future<void> load() async {
    final load = ++_loads;
    if (state is! DuaCategoriesLoaded) emit(const DuaCategoriesLoading());
    final result = await _getCategories();
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) when data.isEmpty => const DuaCategoriesEmpty(),
      ApiSuccess(:final data) => DuaCategoriesLoaded(data),
      ApiFailure(:final failure) => DuaCategoriesFailure(failure.message),
    });
  }
}
