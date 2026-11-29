part of 'quran_listen_cubit.dart';

@immutable
sealed class QuranListenState {
  final ListenPreferences preferences;

  const QuranListenState(this.preferences);

  /// The file on the player, if any.
  ListenTrack? get currentTrack => null;

  /// The surah being played or prepared, if any.
  int? get surahNumber => currentTrack?.surahNumber;

  QuranListenState withPreferences(ListenPreferences preferences);
}

final class ListenIdle extends QuranListenState {
  const ListenIdle(super.preferences);

  @override
  ListenIdle withPreferences(ListenPreferences preferences) =>
      ListenIdle(preferences);
}

/// The surah's audio is being fetched.
final class ListenPreparing extends QuranListenState {
  @override
  final int surahNumber;
  final HubReciter reciter;

  const ListenPreparing(
    super.preferences, {
    required this.surahNumber,
    required this.reciter,
  });

  @override
  ListenPreparing withPreferences(ListenPreferences preferences) =>
      ListenPreparing(preferences, surahNumber: surahNumber, reciter: reciter);
}

final class ListenActive extends QuranListenState {
  final ListenQueue queue;
  final List<ListenTrack> tracks;
  final int trackIndex;
  final ListenStatus status;

  const ListenActive(
    super.preferences, {
    required this.queue,
    required this.tracks,
    required this.trackIndex,
    required this.status,
  });

  @override
  ListenTrack get currentTrack => tracks[trackIndex];

  @override
  int get surahNumber => currentTrack.surahNumber;

  HubReciter get reciter => currentTrack.reciter;

  bool get isPlaying => status == ListenStatus.playing;

  bool get isLoading => status == ListenStatus.loading;

  bool get isCompleted => status == ListenStatus.completed;

  /// Whether the surah is played ayah by ayah, so the text can follow.
  bool get followsAyahs => currentTrack.ayah != null;

  bool get hasNext =>
      !queue.isLast || preferences.repeat == ListenRepeat.all;

  bool get hasPrevious =>
      !queue.isFirst || preferences.repeat == ListenRepeat.all;

  ListenActive copyWith({
    ListenQueue? queue,
    int? trackIndex,
    ListenStatus? status,
  }) => ListenActive(
    preferences,
    queue: queue ?? this.queue,
    tracks: tracks,
    trackIndex: trackIndex ?? this.trackIndex,
    status: status ?? this.status,
  );

  @override
  ListenActive withPreferences(ListenPreferences preferences) => ListenActive(
    preferences,
    queue: queue,
    tracks: tracks,
    trackIndex: trackIndex,
    status: status,
  );
}

final class ListenFailure extends QuranListenState {
  final String message;
  @override
  final int surahNumber;
  final HubReciter reciter;

  const ListenFailure(
    super.preferences, {
    required this.message,
    required this.surahNumber,
    required this.reciter,
  });

  @override
  ListenFailure withPreferences(ListenPreferences preferences) => ListenFailure(
    preferences,
    message: message,
    surahNumber: surahNumber,
    reciter: reciter,
  );
}
