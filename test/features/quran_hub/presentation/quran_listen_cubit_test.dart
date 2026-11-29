import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_listening.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/listen/quran_listen_cubit.dart';

import '../quran_hub_fakes.dart';

void main() {
  late FakeQuranHubRepo hub;
  late FakeListenPlayerRepo player;
  late FakeHubPreferencesRepo preferences;
  late QuranListenCubit cubit;

  setUp(() {
    hub = FakeQuranHubRepo();
    player = FakeListenPlayerRepo();
    preferences = FakeHubPreferencesRepo();
    cubit = listenCubit(hub: hub, player: player, preferences: preferences);
  });

  tearDown(() async {
    await cubit.close();
    await player.dispose();
  });

  /// Lets the player's reports reach the cubit.
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('plays a whole surah by the reciter chosen', () async {
    await cubit.playSurah(18, reciter: sudais);

    final state = cubit.state as ListenActive;
    expect(state.surahNumber, 18);
    expect(state.reciter, sudais);
    expect(player.lastTracks?.single.url, 'https://audio.test/2/18.mp3');
    expect(hub.audioRequests, [(18, sudais.id)]);
  });

  test('remembers the surah last played', () async {
    await cubit.playSurah(36, reciter: alafasy);
    await settle();

    expect(
      preferences.listen.last,
      const ListenHistory(surahNumber: 36, reciterId: 1),
    );
  });

  test('plays ayah by ayah from the ayah asked for', () async {
    await cubit.playSurah(
      2,
      reciter: alafasy,
      fromAyah: 2,
      mode: ListenMode.ayahByAyah,
    );

    final state = cubit.state as ListenActive;
    expect(state.followsAyahs, isTrue);
    expect(state.currentTrack.ayah, 2);
    expect(player.lastStartIndex, 1);
  });

  test('follows the player as it plays', () async {
    await cubit.playSurah(1, reciter: alafasy);

    player.playback.add(
      const ListenPlayback(status: ListenStatus.playing, entry: 0),
    );
    await settle();

    expect((cubit.state as ListenActive).isPlaying, isTrue);
  });

  test('moves on to the next surah once one ends', () async {
    await cubit.playSurah(1, reciter: alafasy, queue: [1, 2, 3]);

    player.playback.add(const ListenPlayback(status: ListenStatus.completed));
    await settle();
    await settle();

    expect(cubit.state.surahNumber, 2);
    expect(player.standBys, 1);
  });

  test('stops after the last surah with repeat off', () async {
    await cubit.playSurah(3, reciter: alafasy, queue: [1, 2, 3]);

    player.playback.add(const ListenPlayback(status: ListenStatus.completed));
    await settle();

    expect((cubit.state as ListenActive).isCompleted, isTrue);
    expect(hub.audioRequests.length, 1);
  });

  test('replays the same surah with repeat one', () async {
    await cubit.cycleRepeat();
    await cubit.cycleRepeat();
    await cubit.playSurah(3, reciter: alafasy, queue: [1, 2, 3]);

    player.playback.add(const ListenPlayback(status: ListenStatus.completed));
    await settle();
    await settle();

    expect(cubit.state.preferences.repeat, ListenRepeat.one);
    expect(hub.audioRequests, [(3, 1), (3, 1)]);
  });

  test('restarts the surah when skipping back past its start', () async {
    await cubit.playSurah(2, reciter: alafasy, queue: [1, 2]);
    player.currentProgress = (
      url: 'https://audio.test/1/2.mp3',
      position: const Duration(seconds: 30),
      duration: const Duration(minutes: 5),
    );

    await cubit.previous();

    expect(player.seeks.single.$2, Duration.zero);
    expect(cubit.state.surahNumber, 2);
  });

  test('goes to the surah before near the start', () async {
    await cubit.playSurah(2, reciter: alafasy, queue: [1, 2]);

    await cubit.previous();

    expect(cubit.state.surahNumber, 1);
  });

  test('a failed fetch is a failure naming the surah', () async {
    hub.audioFailure = const NetworkFailure();

    await cubit.playSurah(5, reciter: alafasy);

    final state = cubit.state as ListenFailure;
    expect(state.surahNumber, 5);
    expect(state.message, const NetworkFailure().message);
  });

  test('retries a failed surah on play', () async {
    hub.audioFailure = const NetworkFailure();
    await cubit.playSurah(5, reciter: alafasy);
    hub.audioFailure = null;

    await cubit.togglePlayPause();

    expect(cubit.state, isA<ListenActive>());
  });

  test('ends when the mushaf or the azkar take the player', () async {
    await cubit.playSurah(1, reciter: alafasy);

    player.takeovers.add(null);
    await settle();

    expect(cubit.state, isA<ListenIdle>());
  });

  test('obeys the controls outside the app', () async {
    await cubit.playSurah(1, reciter: alafasy);

    player.commandsOut.add(ListenCommand.pause);
    await settle();

    expect(player.pauses, 1);
  });

  test('a preview plays one ayah once, whatever the repeat', () async {
    await cubit.cycleRepeat();
    await cubit.preview(
      const ListenTrack(
        surahNumber: 2,
        surahNameArabic: 'البقرة',
        surahNameEnglish: 'Al-Baqarah',
        reciter: sudais,
        url: 'https://audio.test/2/2/255.mp3',
        ayah: 255,
      ),
    );

    player.playback.add(const ListenPlayback(status: ListenStatus.completed));
    await settle();

    expect((cubit.state as ListenActive).isCompleted, isTrue);
    expect(hub.audioRequests, isEmpty);
  });

  test('choosing a reciter replays the surah with them', () async {
    await cubit.playSurah(18, reciter: alafasy);

    await cubit.selectReciter(sudais);

    expect((cubit.state as ListenActive).reciter, sudais);
    expect(preferences.listen.reciterId, sudais.id);
  });

  test('toggles a favourite and keeps it', () async {
    final saved = await cubit.toggleFavorite(67);

    expect(saved, isTrue);
    expect(cubit.state.preferences.favoriteSurahs, [67]);
    expect(preferences.listen.favoriteSurahs, [67]);
  });

  test('speed steps through the choices and reaches the player', () async {
    await cubit.playSurah(1, reciter: alafasy);

    await cubit.cycleSpeed();

    expect(cubit.state.preferences.speed, ListenSpeed.faster);
    expect(player.lastSpeed, ListenSpeed.faster);
  });

  test('stopping leaves nothing on the player', () async {
    await cubit.playSurah(1, reciter: alafasy);

    await cubit.stop();

    expect(cubit.state, isA<ListenIdle>());
    expect(player.stops, 1);
  });

  test('a sleep timer can be set and cancelled', () {
    cubit.setSleepTimer(const Duration(minutes: 15));
    expect(cubit.sleepEndsAt, isNotNull);

    cubit.setSleepTimer(null);
    expect(cubit.sleepEndsAt, isNull);
  });
}
