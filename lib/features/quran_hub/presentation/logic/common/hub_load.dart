import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

/// One thing loaded from the hub: loading, loaded, or failed with an
/// Arabic message.
@immutable
sealed class HubLoad<T> {
  const HubLoad();

  T? get dataOrNull => switch (this) {
    HubLoaded<T>(:final data) => data,
    _ => null,
  };
}

final class HubLoading<T> extends HubLoad<T> {
  /// What was shown before, kept on screen while it reloads.
  final T? previous;

  const HubLoading({this.previous});

  @override
  T? get dataOrNull => previous;
}

final class HubLoaded<T> extends HubLoad<T> {
  final T data;

  const HubLoaded(this.data);
}

final class HubLoadFailed<T> extends HubLoad<T> {
  final String message;

  const HubLoadFailed(this.message);
}

/// A cubit that loads one thing through [fetch], showing only the latest
/// load's outcome and keeping the last result on screen while reloading.
abstract class HubLoadCubit<T> extends Cubit<HubLoad<T>> {
  HubLoadCubit() : super(HubLoading<T>());

  int _loads = 0;

  @protected
  Future<ApiResult<T>> fetch();

  Future<void> load() async {
    final load = ++_loads;
    emit(HubLoading<T>(previous: state.dataOrNull));
    final result = await fetch();
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) => HubLoaded<T>(data),
      ApiFailure(:final failure) => HubLoadFailed<T>(failure.message),
    });
  }
}
