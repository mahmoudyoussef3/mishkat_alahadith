import 'dart:async';

import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/collection_reminder.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_audio.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_catalog.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_listening.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/surah_download.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/repos/collection_reminder_repo.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/repos/quran_hub_repos.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/repos/surah_downloads_repo.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_hub_preferences_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_listen_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/surah_download_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/downloads/surah_downloads_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/listen/quran_listen_cubit.dart';

const alafasy = HubReciter(
  id: 1,
  name: 'Mishary Rashid Alafasy',
  nameArabic: 'مشاري راشد العفاسي',
  style: ReciterStyle.murattal,
);

const sudais = HubReciter(
  id: 2,
  name: 'Abdul Rahman Al-Sudais',
  nameArabic: 'عبدالرحمن السديس',
  style: ReciterStyle.murattal,
);

/// [surah] by [reciter]: one whole-surah file, unless not [whole], and
/// [ayahs] ayah files.
SurahAudio surahAudio(
  int surah, {
  HubReciter reciter = alafasy,
  int ayahs = 3,
  bool whole = true,
}) => SurahAudio(
  surahNumber: surah,
  surahNameArabic: 'سورة $surah',
  surahNameEnglish: 'Surah $surah',
  reciter: reciter,
  fullSurahUrl: whole ? 'https://audio.test/${reciter.id}/$surah.mp3' : '',
  ayahs: [
    for (var a = 1; a <= ayahs; a++)
      AyahAudioRef(
        verseKey: '$surah:$a',
        ayah: a,
        url: 'https://audio.test/${reciter.id}/$surah/$a.mp3',
      ),
  ],
);

/// A [QuranHubRepo] answering surah audio from memory; every other call
/// is unused by the listening tests and throws.
class FakeQuranHubRepo implements QuranHubRepo {
  final List<(int, int)> audioRequests = [];
  Failure? audioFailure;

  /// Whether the reciters recorded each surah whole, not only ayah by ayah.
  bool wholeSurahs = true;

  /// What surah audio waits for, when set.
  Completer<void>? audioGate;

  @override
  Future<ApiResult<SurahAudio>> getSurahAudio(int surah, int reciterId) async {
    audioRequests.add((surah, reciterId));
    await audioGate?.future;
    final failure = audioFailure;
    if (failure != null) return ApiResult.failure(failure);
    final reciter = reciterId == sudais.id ? sudais : alafasy;
    return ApiResult.success(
      surahAudio(surah, reciter: reciter, whole: wholeSurahs),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

/// The player, recording what it is asked and reporting what a test says.
class FakeListenPlayerRepo implements QuranListenPlayerRepo {
  final playback = StreamController<ListenPlayback>.broadcast();
  final commandsOut = StreamController<ListenCommand>.broadcast();
  final takeovers = StreamController<void>.broadcast();

  List<ListenTrack>? lastTracks;
  int? lastStartIndex;
  ListenSpeed? lastSpeed;
  int pauses = 0;
  int resumes = 0;
  int stops = 0;
  int standBys = 0;
  final List<int> skips = [];
  final List<(String, Duration)> seeks = [];
  ListenProgress? currentProgress;
  bool failPlay = false;

  @override
  Future<ApiResult<void>> play(
    List<ListenTrack> tracks, {
    required int startIndex,
    required bool loopEach,
    required ListenSpeed speed,
  }) async {
    if (failPlay) {
      return const ApiResult.failure(UnexpectedFailure(FailureMessages.audio));
    }
    lastTracks = tracks;
    lastStartIndex = startIndex;
    lastSpeed = speed;
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> pause() async {
    pauses++;
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> resume() async {
    resumes++;
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> standBy() async {
    standBys++;
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> stop() async {
    stops++;
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> skipTo(int index) async {
    skips.add(index);
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> seek(String url, Duration position) async {
    seeks.add((url, position));
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> setSpeed(ListenSpeed speed) async {
    lastSpeed = speed;
    return const ApiResult.success(null);
  }

  @override
  ListenProgress? get progress => currentProgress;

  @override
  Stream<ListenPlayback> watch() => playback.stream;

  @override
  Stream<ListenCommand> commands() => commandsOut.stream;

  @override
  Stream<void> takenOver() => takeovers.stream;

  Future<void> dispose() async {
    await playback.close();
    await commandsOut.close();
    await takeovers.close();
  }
}

/// [surah] by [reciterId] as the downloads fake keeps it.
DownloadedSurah downloadedSurah(int surah, {int reciterId = 1}) =>
    DownloadedSurah(
      surahNumber: surah,
      reciterId: reciterId,
      surahNameArabic: 'سورة $surah',
      surahNameEnglish: 'Surah $surah',
      url: 'file:///downloads/$reciterId/$surah.mp3',
      sizeBytes: 3 * 1024 * 1024,
    );

/// Surahs on the "device", in memory. Downloads wait on [gate] when set,
/// and fail with [failure] when set; reads of every download wait on
/// [readGate], answering what was saved when they began.
class FakeSurahDownloadsRepo implements SurahDownloadsRepo {
  final Map<SurahDownloadKey, DownloadedSurah> saved = {};
  final List<SurahAudio> downloads = [];
  final List<SurahDownloadKey> cancelled = [];
  final Map<SurahDownloadKey, void Function()> _stops = {};
  Completer<void>? gate;
  Completer<void>? readGate;
  Failure? failure;
  bool failReads = false;
  void Function(double? fraction)? onProgress;

  @override
  Future<ApiResult<List<DownloadedSurah>>> getDownloads() async {
    final snapshot = saved.values.toList();
    await readGate?.future;
    return failReads
        ? const ApiResult.failure(CacheFailure())
        : ApiResult.success(snapshot);
  }

  @override
  Future<ApiResult<DownloadedSurah?>> getDownload(
    int surah,
    int reciterId,
  ) async =>
      failReads
          ? const ApiResult.failure(CacheFailure())
          : ApiResult.success(saved[(surah: surah, reciterId: reciterId)]);

  @override
  Future<ApiResult<DownloadedSurah>> download(
    SurahAudio audio, {
    void Function(double? fraction)? onProgress,
    bool Function()? isCancelled,
  }) async {
    const stopped = ApiResult<DownloadedSurah>.failure(
      NetworkFailure('تم إلغاء الطلب.'),
    );
    if (isCancelled?.call() ?? false) return stopped;
    downloads.add(audio);
    this.onProgress = onProgress;
    final key = (surah: audio.surahNumber, reciterId: audio.reciter.id);
    var cancelledHere = false;
    void stop() => cancelledHere = true;
    _stops[key] = stop;
    await gate?.future;
    if (_stops[key] == stop) _stops.remove(key);
    if (cancelledHere) return stopped;
    final failure = this.failure;
    if (failure != null) return ApiResult.failure(failure);
    final download = downloadedSurah(
      audio.surahNumber,
      reciterId: audio.reciter.id,
    );
    saved[key] = download;
    return ApiResult.success(download);
  }

  @override
  ApiResult<void> cancel(int surah, int reciterId) {
    final key = (surah: surah, reciterId: reciterId);
    cancelled.add(key);
    _stops.remove(key)?.call();
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> delete(int surah, int reciterId) async {
    if (failReads) return const ApiResult.failure(CacheFailure());
    saved.remove((surah: surah, reciterId: reciterId));
    return const ApiResult.success(null);
  }
}

/// A [SurahDownloadsCubit] over fakes, with real use cases.
SurahDownloadsCubit downloadsCubit({
  FakeQuranHubRepo? hub,
  FakeSurahDownloadsRepo? downloads,
}) {
  final repo = hub ?? FakeQuranHubRepo();
  final saved = downloads ?? FakeSurahDownloadsRepo();
  return SurahDownloadsCubit(
    GetDownloadedSurahsUseCase(saved),
    DownloadSurahUseCase(repo, saved),
    CancelSurahDownloadUseCase(saved),
    DeleteSurahDownloadUseCase(saved),
  );
}

/// Preferences in memory.
class FakeHubPreferencesRepo implements QuranHubPreferencesRepo {
  ListenPreferences listen;
  ReadingPreferences reading;
  bool failSaves = false;
  int listenSaves = 0;

  FakeHubPreferencesRepo({
    this.listen = ListenPreferences.defaults,
    this.reading = ReadingPreferences.defaults,
  });

  @override
  Future<ApiResult<ListenPreferences>> getListenPreferences() async =>
      ApiResult.success(listen);

  @override
  Future<ApiResult<void>> saveListenPreferences(
    ListenPreferences preferences,
  ) async {
    if (failSaves) return const ApiResult.failure(CacheFailure());
    listenSaves++;
    listen = preferences;
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<ReadingPreferences>> getReadingPreferences() async =>
      ApiResult.success(reading);

  @override
  Future<ApiResult<void>> saveReadingPreferences(
    ReadingPreferences preferences,
  ) async {
    if (failSaves) return const ApiResult.failure(CacheFailure());
    reading = preferences;
    return const ApiResult.success(null);
  }
}

/// A [QuranListenCubit] over fakes, with real use cases.
QuranListenCubit listenCubit({
  FakeQuranHubRepo? hub,
  FakeListenPlayerRepo? player,
  FakeHubPreferencesRepo? preferences,
  FakeSurahDownloadsRepo? downloads,
}) {
  final repo = hub ?? FakeQuranHubRepo();
  final play = player ?? FakeListenPlayerRepo();
  final prefs = preferences ?? FakeHubPreferencesRepo();
  return QuranListenCubit(
    GetListenPreferencesUseCase(prefs),
    SaveListenPreferencesUseCase(prefs),
    ToggleFavoriteSurahUseCase(prefs),
    StartListeningUseCase(repo, play, downloads ?? FakeSurahDownloadsRepo()),
    PlayListenTracksUseCase(play),
    PauseListeningUseCase(play),
    ResumeListeningUseCase(play),
    StandByListeningUseCase(play),
    StopListeningUseCase(play),
    SkipListeningToUseCase(play),
    SeekListeningUseCase(play),
    SetListeningSpeedUseCase(play),
    WatchListeningUseCase(play),
  );
}

/// Records what reaches the collection reminders.
class FakeCollectionReminderRepo implements CollectionReminderRepo {
  bool enabled;
  bool permissionGranted;
  bool failEnabledRead;
  final List<List<CollectionReminder>> scheduled = [];
  int cancels = 0;

  FakeCollectionReminderRepo({
    this.enabled = false,
    this.permissionGranted = true,
    this.failEnabledRead = false,
  });

  @override
  Future<ApiResult<bool>> isEnabled() async =>
      failEnabledRead
          ? const ApiResult.failure(CacheFailure('no choice'))
          : ApiResult.success(enabled);

  @override
  Future<ApiResult<void>> setEnabled(bool enabled) async {
    if (enabled && !permissionGranted) {
      return const ApiResult.failure(UnexpectedFailure('permission'));
    }
    this.enabled = enabled;
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> schedule(List<CollectionReminder> reminders) async {
    scheduled.add(reminders);
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> cancel() async {
    cancels++;
    return const ApiResult.success(null);
  }
}
