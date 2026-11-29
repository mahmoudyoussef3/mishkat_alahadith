part of 'asma_name_detail_cubit.dart';

@immutable
sealed class AsmaNameDetailState {
  const AsmaNameDetailState();
}

final class AsmaNameDetailLoading extends AsmaNameDetailState {
  final int number;

  /// The name shown before, kept on screen while the next loads.
  final AsmaNameDetail? previous;

  const AsmaNameDetailLoading(this.number, {this.previous});
}

final class AsmaNameDetailLoaded extends AsmaNameDetailState {
  final AsmaNameDetail detail;

  const AsmaNameDetailLoaded(this.detail);
}

final class AsmaNameDetailFailure extends AsmaNameDetailState {
  final int number;
  final String message;

  const AsmaNameDetailFailure({required this.number, required this.message});
}
