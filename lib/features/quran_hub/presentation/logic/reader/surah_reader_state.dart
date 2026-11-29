part of 'surah_reader_cubit.dart';

@immutable
sealed class SurahReaderState {
  final ReadingPreferences preferences;

  const SurahReaderState(this.preferences);
}

final class SurahReaderLoading extends SurahReaderState {
  /// The surah shown before, kept while it is fetched in another script or
  /// translation.
  final SurahReading? previous;

  const SurahReaderLoading(super.preferences, {this.previous});
}

final class SurahReaderReady extends SurahReaderState {
  final SurahReading reading;

  const SurahReaderReady(super.preferences, this.reading);
}

final class SurahReaderFailure extends SurahReaderState {
  final String message;

  const SurahReaderFailure(super.preferences, this.message);
}
