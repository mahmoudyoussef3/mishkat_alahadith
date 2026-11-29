part of 'random_dua_cubit.dart';

@immutable
sealed class RandomDuaState {
  const RandomDuaState();
}

final class RandomDuaLoading extends RandomDuaState {
  /// The dua shown before, kept on screen while another loads.
  final DuaDetail? previous;

  const RandomDuaLoading({this.previous});
}

final class RandomDuaLoaded extends RandomDuaState {
  final DuaDetail detail;

  const RandomDuaLoaded(this.detail);
}

final class RandomDuaFailure extends RandomDuaState {
  final String message;

  const RandomDuaFailure(this.message);
}
