import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua_category.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua_detail.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/get_category_duas_use_case.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/get_dua_use_case.dart';

part 'dua_detail_state.dart';

/// One dua, with the rest of its category to step through.
class DuaDetailCubit extends Cubit<DuaDetailState> {
  final GetDuaUseCase _getDua;
  final GetCategoryDuasUseCase _getCategoryDuas;

  /// Counts loads, so only the latest one is shown.
  int _loads = 0;
  int? _id;

  DuaDetailCubit(this._getDua, this._getCategoryDuas)
    : super(const DuaDetailLoading());

  /// Shows the dua numbered [id], then loads its category so the reader
  /// can step to the one before or after it.
  Future<void> load(int id) async {
    final load = ++_loads;
    _id = id;
    emit(const DuaDetailLoading());
    final result = await _getDua(id);
    if (isClosed || load != _loads) return;
    switch (result) {
      case ApiFailure(:final failure):
        emit(DuaDetailFailure(failure.message));
      case ApiSuccess(data: null):
        emit(const DuaDetailNotFound());
      case ApiSuccess(data: final DuaDetail detail):
        emit(
          DuaDetailLoaded(
            dua: detail.dua,
            category: detail.category,
            siblings: [detail.dua],
            index: 0,
          ),
        );
        await _loadSiblings(load, detail);
    }
  }

  Future<void> retry() async {
    final id = _id;
    if (id != null) await load(id);
  }

  void showNext() {
    final current = state;
    if (current is DuaDetailLoaded && current.hasNext) {
      emit(current.at(current.index + 1));
    }
  }

  void showPrevious() {
    final current = state;
    if (current is DuaDetailLoaded && current.hasPrevious) {
      emit(current.at(current.index - 1));
    }
  }

  /// Without its category the dua is still shown; only stepping is off.
  Future<void> _loadSiblings(int load, DuaDetail detail) async {
    final result = await _getCategoryDuas(detail.dua.categoryId);
    if (isClosed || load != _loads) return;
    if (result case ApiSuccess(:final data)) {
      final index = data.duas.indexOf(detail.dua);
      final current = state;
      if (index < 0 || current is! DuaDetailLoaded) return;
      emit(
        DuaDetailLoaded(
          dua: data.duas[index],
          category: detail.category,
          siblings: data.duas,
          index: index,
        ),
      );
    }
  }
}
