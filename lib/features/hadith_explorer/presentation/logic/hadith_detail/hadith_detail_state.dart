part of 'hadith_detail_cubit.dart';

@immutable
sealed class HadithDetailState {
  /// The number shown, as asked for (`7`, `2787.2`).
  final String number;

  /// The whole number to step back to; null at the first hadith.
  final int? previous;

  /// The whole number to step on to; null past the collection's end, when
  /// its size is known.
  final int? next;

  const HadithDetailState({required this.number, this.previous, this.next});
}

final class HadithDetailLoading extends HadithDetailState {
  const HadithDetailLoading({
    required super.number,
    super.previous,
    super.next,
  });
}

final class HadithDetailLoaded extends HadithDetailState {
  final UmmahHadith hadith;

  const HadithDetailLoaded(
    this.hadith, {
    required super.number,
    super.previous,
    super.next,
  });
}

/// The collection has no hadith with this number.
final class HadithDetailNotFound extends HadithDetailState {
  const HadithDetailNotFound({
    required super.number,
    super.previous,
    super.next,
  });
}

final class HadithDetailFailure extends HadithDetailState {
  final String message;

  const HadithDetailFailure(
    this.message, {
    required super.number,
    super.previous,
    super.next,
  });
}
