part of 'asma_home_cubit.dart';

@immutable
sealed class AsmaHomeState {
  const AsmaHomeState();
}

final class AsmaHomeLoading extends AsmaHomeState {
  const AsmaHomeLoading();
}

final class AsmaHomeLoaded extends AsmaHomeState {
  final AsmaUlHusna asma;

  const AsmaHomeLoaded(this.asma);
}

final class AsmaHomeEmpty extends AsmaHomeState {
  const AsmaHomeEmpty();
}

final class AsmaHomeFailure extends AsmaHomeState {
  final String message;

  const AsmaHomeFailure(this.message);
}
