part of 'random_hadith_cubit.dart';

@immutable
sealed class RandomHadithState {
  /// The collection the hadith is picked from; null for all of them.
  final String? collection;

  const RandomHadithState({this.collection});
}

final class RandomHadithLoading extends RandomHadithState {
  /// The hadith shown before, kept on screen while another loads.
  final UmmahHadith? previous;

  const RandomHadithLoading({super.collection, this.previous});
}

final class RandomHadithLoaded extends RandomHadithState {
  final UmmahHadith hadith;

  const RandomHadithLoaded(this.hadith, {super.collection});
}

final class RandomHadithFailure extends RandomHadithState {
  final String message;

  const RandomHadithFailure(this.message, {super.collection});
}
