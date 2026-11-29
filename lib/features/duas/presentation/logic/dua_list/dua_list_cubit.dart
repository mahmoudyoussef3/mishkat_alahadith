import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua_collection.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/get_category_duas_use_case.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/get_duas_collection_use_case.dart';

part 'dua_list_state.dart';

/// The duas of one category, or every dua grouped by category.
class DuaListCubit extends Cubit<DuaListState> {
  final GetCategoryDuasUseCase _getCategoryDuas;
  final GetDuasCollectionUseCase _getAllDuas;

  /// Counts loads, so only the latest one is shown.
  int _loads = 0;
  String? _categoryId;

  DuaListCubit(this._getCategoryDuas, this._getAllDuas)
    : super(const DuaListLoading());

  /// Loads the duas of [categoryId], or every dua when it is null.
  Future<void> load(String? categoryId) async {
    final load = ++_loads;
    _categoryId = categoryId;
    emit(const DuaListLoading());
    final result = await _groups(categoryId);
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) when data.isEmpty => const DuaListEmpty(),
      ApiSuccess(:final data) => DuaListLoaded(data),
      ApiFailure(:final failure) => DuaListFailure(failure.message),
    });
  }

  Future<void> retry() => load(_categoryId);

  Future<ApiResult<List<DuaGroup>>> _groups(String? categoryId) async {
    if (categoryId == null) {
      return switch (await _getAllDuas()) {
        ApiSuccess(:final data) => ApiResult.success(data.groupByCategory()),
        ApiFailure(:final failure) => ApiResult.failure(failure),
      };
    }
    return switch (await _getCategoryDuas(categoryId)) {
      ApiSuccess(:final data) => ApiResult.success([
        if (!data.isEmpty) DuaGroup(category: data.category, duas: data.duas),
      ]),
      ApiFailure(:final failure) => ApiResult.failure(failure),
    };
  }
}
