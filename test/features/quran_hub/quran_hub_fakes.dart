import 'dart:async';

import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_audio.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_catalog.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_listening.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/repos/quran_hub_repos.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_hub_preferences_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_listen_use_cases.dart';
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

/// [surah] by [reciter]: one whole-surah file and [ayahs] ayah files.
SurahAudio surahAudio(int surah, {HubReciter reciter = alafasy, int ayahs = 3}) =>
    SurahAudio(
      surahNumber: surah,
      surahNameArabic: 'سورة $surah',
      surahNameEnglish: 'Surah $surah',
      reciter: reciter,
      fullSurahUrl: 'https://audio.test/${reciter.id}/$surah.mp3',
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

  @override
  Future<ApiResult<SurahAudio>> getSurahAudio(int surah, int reciterId) async {
    audioRequests.add((surah, reciterId));
    final failure = audioFailure;
    if (failure != null) return ApiResult.failure(failure);
    final reciter = reciterId == sudais.id ? sudais : alafasy;
    return ApiResult.success(surahAudio(surah, reciter: reciter));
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
}) {
  final repo = hub ?? FakeQuranHubRepo();
  final play = player ?? FakeListenPlayerRepo();
  final prefs = preferences ?? FakeHubPreferencesRepo();
  return QuranListenCubit(
    GetListenPreferencesUseCase(prefs),
    SaveListenPreferencesUseCase(prefs),
    ToggleFavoriteSurahUseCase(prefs),
    StartListeningUseCase(repo, play),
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
