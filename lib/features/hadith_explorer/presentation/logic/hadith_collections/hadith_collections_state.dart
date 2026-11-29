part of 'hadith_collections_cubit.dart';

@immutable
sealed class HadithCollectionsState {
  const HadithCollectionsState();
}

final class HadithCollectionsLoading extends HadithCollectionsState {
  const HadithCollectionsLoading();
}

final class HadithCollectionsLoaded extends HadithCollectionsState {
  final HadithCollectionsOverview overview;

  const HadithCollectionsLoaded(this.overview);
}

final class HadithCollectionsFailure extends HadithCollectionsState {
  final String message;

  const HadithCollectionsFailure(this.message);
}
