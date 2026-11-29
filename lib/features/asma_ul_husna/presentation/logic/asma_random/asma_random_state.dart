part of 'asma_random_cubit.dart';

@immutable
sealed class AsmaRandomState {
  const AsmaRandomState();
}

final class AsmaRandomLoading extends AsmaRandomState {
  /// The name shown before, kept on screen while another loads.
  final AsmaRandomName? previous;

  const AsmaRandomLoading({this.previous});
}

final class AsmaRandomLoaded extends AsmaRandomState {
  final AsmaRandomName random;

  const AsmaRandomLoaded(this.random);
}

final class AsmaRandomFailure extends AsmaRandomState {
  final String message;

  const AsmaRandomFailure(this.message);
}
