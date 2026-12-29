import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_listening.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_listen_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/surah_download_use_cases.dart';

import '../quran_hub_fakes.dart';

void main() {
  late FakeQuranHubRepo hub;
  late FakeListenPlayerRepo player;
  late FakeSurahDownloadsRepo downloads;

  setUp(() {
    hub = FakeQuranHubRepo();
    player = FakeListenPlayerRepo();
    downloads = FakeSurahDownloadsRepo();
  });

  tearDown(() => player.dispose());

  group('StartListeningUseCase', () {
    Future<ApiResult<({List<ListenTrack> tracks, int startIndex})>> start(
      int surah, {
      ListenMode mode = ListenMode.surah,
      int? fromAyah,
    }) => StartListeningUseCase(hub, player, downloads)(
      surah,
      reciter: alafasy,
      mode: mode,
      speed: ListenSpeed.normal,
      loopEach: false,
      fromAyah: fromAyah,
    );

    test(
      'plays a downloaded surah from the device, asking no network',
      () async {
        downloads.saved[(surah: 18, reciterId: 1)] = downloadedSurah(18);

        await start(18);

        expect(player.lastTracks?.single.url, downloadedSurah(18).url);
        expect(player.lastTracks?.single.surahNameArabic, 'سورة 18');
        expect(hub.audioRequests, isEmpty);
      },
    );

    test('streams a surah that is not downloaded', () async {
      await start(18);

      expect(player.lastTracks?.single.url, 'https://audio.test/1/18.mp3');
    });

    test('streams a download by another reciter', () async {
      downloads.saved[(surah: 18, reciterId: 2)] = downloadedSurah(
        18,
        reciterId: 2,
      );

      await start(18);

      expect(player.lastTracks?.single.url, 'https://audio.test/1/18.mp3');
    });

    test('streams ayah by ayah online even when downloaded', () async {
      downloads.saved[(surah: 2, reciterId: 1)] = downloadedSurah(2);

      await start(2, mode: ListenMode.ayahByAyah);

      expect(player.lastTracks, hasLength(3));
      expect(player.lastTracks?.first.ayah, 1);
    });

    test('plays the download offline when ayah by ayah', () async {
      downloads.saved[(surah: 2, reciterId: 1)] = downloadedSurah(2);
      hub.audioFailure = const NetworkFailure();

      final result = await start(2, mode: ListenMode.ayahByAyah);

      expect(result, isA<ApiSuccess>());
      expect(player.lastTracks?.single.url, downloadedSurah(2).url);
    });

    test('fails offline when asked to start at an ayah', () async {
      downloads.saved[(surah: 2, reciterId: 1)] = downloadedSurah(2);
      hub.audioFailure = const NetworkFailure();

      final result = await start(2, mode: ListenMode.ayahByAyah, fromAyah: 2);

      expect((result as ApiFailure).failure, isA<NetworkFailure>());
      expect(player.lastTracks, isNull);
    });

    test('streams when the downloads cannot be read', () async {
      downloads.failReads = true;

      final result = await start(18);

      expect(result, isA<ApiSuccess>());
      expect(player.lastTracks?.single.url, 'https://audio.test/1/18.mp3');
    });
  });

  group('DownloadSurahUseCase', () {
    test('downloads the whole-surah file of the reciter', () async {
      final result = await DownloadSurahUseCase(hub, downloads)(18, 2);

      expect(result, isA<ApiSuccess>());
      expect(
        downloads.downloads.single.fullSurahUrl,
        'https://audio.test/2/18.mp3',
      );
    });

    test(
      'refuses a reciter who recorded the surah only ayah by ayah',
      () async {
        hub.wholeSurahs = false;

        final result = await DownloadSurahUseCase(hub, downloads)(18, 1);

        expect(
          (result as ApiFailure).failure.message,
          FailureMessages.audioUnavailable,
        );
        expect(downloads.downloads, isEmpty);
      },
    );

    test('starts nothing when called off while the surah was found', () async {
      final result = await DownloadSurahUseCase(hub, downloads)(
        18,
        1,
        isCancelled: () => true,
      );

      expect(result, isA<ApiFailure>());
      expect(downloads.downloads, isEmpty);
    });

    test('passes on a failure to find the surah', () async {
      hub.audioFailure = const NetworkFailure();

      final result = await DownloadSurahUseCase(hub, downloads)(18, 1);

      expect((result as ApiFailure).failure, isA<NetworkFailure>());
      expect(downloads.downloads, isEmpty);
    });
  });
}
