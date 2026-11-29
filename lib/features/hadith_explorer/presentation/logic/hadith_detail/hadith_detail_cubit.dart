import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../../domain/entities/hadith_number.dart';
import '../../../domain/entities/ummah_hadith.dart';
import '../../../domain/usecases/get_hadith_by_number_use_case.dart';
import '../hadith_failure_message.dart';

part 'hadith_detail_state.dart';

/// One hadith of a collection, stepped through by whole number.
class HadithDetailCubit extends Cubit<HadithDetailState> {
  final GetHadithByNumberUseCase _getHadith;

  /// Counts loads, so only the latest one is shown.
  int _loads = 0;
  String _collection = '';
  int? _total;

  HadithDetailCubit(this._getHadith)
    : super(const HadithDetailLoading(number: ''));

  /// Shows the hadith numbered [number] in [collection]. [total], the
  /// collection's size when known, bounds stepping forward.
  Future<void> load(String collection, String number, {int? total}) {
    _collection = collection;
    _total = total;
    return _show(number);
  }

  Future<void> showPrevious() async {
    final previous = state.previous;
    if (previous != null) await _show('$previous');
  }

  Future<void> showNext() async {
    final next = state.next;
    if (next != null) await _show('$next');
  }

  Future<void> retry() => _show(state.number);

  Future<void> _show(String raw) async {
    final load = ++_loads;
    final parsed = HadithNumber.tryParse(raw);
    final number = parsed?.text ?? raw.trim();
    final previous = parsed?.previous;
    final next = parsed?.nextWithin(_total);
    emit(HadithDetailLoading(number: number, previous: previous, next: next));
    final result = await _getHadith(collection: _collection, number: number);
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(data: final hadith?) => HadithDetailLoaded(
        hadith,
        number: number,
        previous: previous,
        next: next,
      ),
      ApiSuccess() => HadithDetailNotFound(
        number: number,
        previous: previous,
        next: next,
      ),
      ApiFailure(:final failure) => HadithDetailFailure(
        hadithFailureMessage(failure),
        number: number,
        previous: previous,
        next: next,
      ),
    });
  }
}
