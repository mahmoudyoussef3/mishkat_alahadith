import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/downloads/surah_downloads_cubit.dart';

import '../quran_hub_fakes.dart';

void main() {
  late FakeQuranHubRepo hub;
  late FakeSurahDownloadsRepo downloads;
  late SurahDownloadsCubit cubit;

  setUp(() {
    hub = FakeQuranHubRepo();
    downloads = FakeSurahDownloadsRepo();
    cubit = downloadsCubit(hub: hub, downloads: downloads);
  });

  tearDown(() => cubit.close());

  test('shows the surahs already on the device', () async {
    downloads.saved[(surah: 36, reciterId: 1)] = downloadedSurah(36);

    await cubit.load();

    expect(cubit.state.statusOf(36, 1), isA<SurahDownloaded>());
    expect(cubit.state.statusOf(36, 2), const SurahNotDownloaded());
  });

  test('shows a download under way, then the surah saved', () async {
    downloads.gate = Completer<void>();

    final download = cubit.download(18, 1);
    await Future<void>.delayed(Duration.zero);
    final during = cubit.state.statusOf(18, 1);
    downloads.gate!.complete();
    final message = await download;

    expect(during, const SurahDownloading(null));
    expect(message, isNull);
    expect(cubit.state.statusOf(18, 1), SurahDownloaded(downloadedSurah(18)));
  });

  test('shows progress by whole percent', () async {
    downloads.gate = Completer<void>();
    final shown = <SurahDownloads>[];
    final subscription = cubit.stream.listen(shown.add);

    final download = cubit.download(18, 1);
    await Future<void>.delayed(Duration.zero);
    for (final fraction in [0.101, 0.104, 0.109, 0.25]) {
      downloads.onProgress!(fraction);
    }
    downloads.gate!.complete();
    await download;
    // The stream hands each state over a microtask after it is emitted.
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();

    final progress = [
      for (final state in shown)
        if (state.statusOf(18, 1) case SurahDownloading(:final progress?))
          progress,
    ];
    expect(progress, [0.101, 0.25]);
  });

  test('a failed download gives its message and is over', () async {
    downloads.failure = const NetworkFailure();

    final message = await cubit.download(18, 1);

    expect(message, FailureMessages.noConnection);
    expect(cubit.state.statusOf(18, 1), const SurahNotDownloaded());
  });

  test('a surah not found gives the unavailable message', () async {
    hub.audioFailure = const ServerFailure(FailureMessages.server, 404);

    final message = await cubit.download(18, 1);

    expect(message, FailureMessages.audioUnavailable);
  });

  test('a cancelled download is over without a message', () async {
    downloads.gate = Completer<void>();

    final download = cubit.download(18, 1);
    await Future<void>.delayed(Duration.zero);
    cubit.cancel(18, 1);
    final cancelled = cubit.state.statusOf(18, 1);
    downloads.gate!.complete();
    final message = await download;

    expect(cancelled, const SurahNotDownloaded());
    expect(downloads.cancelled, [(surah: 18, reciterId: 1)]);
    expect(message, isNull);
    expect(cubit.state.statusOf(18, 1), const SurahNotDownloaded());
  });

  test('a cancel while the surah is being found starts no download', () async {
    hub.audioGate = Completer<void>();

    final download = cubit.download(18, 1);
    await Future<void>.delayed(Duration.zero);
    cubit.cancel(18, 1);
    hub.audioGate!.complete();
    final message = await download;

    expect(message, isNull);
    expect(downloads.downloads, isEmpty);
    expect(cubit.state.statusOf(18, 1), const SurahNotDownloaded());
  });

  test('downloads again after a cancel, whatever the first reports', () async {
    downloads.gate = Completer<void>();

    final first = cubit.download(18, 1);
    await Future<void>.delayed(Duration.zero);
    cubit.cancel(18, 1);
    final second = cubit.download(18, 1);
    await Future<void>.delayed(Duration.zero);
    final during = cubit.state.statusOf(18, 1);
    downloads.gate!.complete();
    final messages = await (first, second).wait;

    expect(during, const SurahDownloading(null));
    expect(messages, (null, null));
    expect(cubit.state.statusOf(18, 1), isA<SurahDownloaded>());
  });

  test('keeps a surah saved while the device was being read', () async {
    downloads.readGate = Completer<void>();

    final load = cubit.load();
    await Future<void>.delayed(Duration.zero);
    await cubit.download(18, 1);
    downloads.readGate!.complete();
    await load;

    expect(cubit.state.statusOf(18, 1), isA<SurahDownloaded>());
  });

  test('a second tap while downloading starts nothing more', () async {
    downloads.gate = Completer<void>();

    final first = cubit.download(18, 1);
    await Future<void>.delayed(Duration.zero);
    await cubit.download(18, 1);
    downloads.gate!.complete();
    await first;

    expect(downloads.downloads, hasLength(1));
  });

  test('removes a surah from the device', () async {
    downloads.saved[(surah: 36, reciterId: 1)] = downloadedSurah(36);
    await cubit.load();

    final deleted = await cubit.delete(36, 1);

    expect(deleted, isTrue);
    expect(cubit.state.statusOf(36, 1), const SurahNotDownloaded());
  });

  test('keeps a surah shown when it could not be removed', () async {
    downloads.saved[(surah: 36, reciterId: 1)] = downloadedSurah(36);
    await cubit.load();
    downloads.failReads = true;

    final deleted = await cubit.delete(36, 1);

    expect(deleted, isFalse);
    expect(cubit.state.statusOf(36, 1), isA<SurahDownloaded>());
  });
}
