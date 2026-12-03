import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/datasources/surah_downloads_local_datasource.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/repos/surah_downloads_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_audio.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/surah_download.dart';

import '../quran_hub_fakes.dart';

/// Answers every request itself instead of going to the network, honouring
/// cancellation as a real adapter does.
class _FakeAdapter implements HttpClientAdapter {
  static const List<int> audio = [1, 2, 3, 4, 5, 6, 7, 8];

  bool offline = false;

  /// The file arrives, then the device has no room left for it.
  bool diskFull = false;
  Completer<void>? gate;
  final List<String> urls = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    urls.add(options.uri.toString());
    final gate = this.gate;
    if (gate != null) {
      var cancelled = false;
      await Future.any([
        gate.future,
        if (cancelFuture != null) cancelFuture.then((_) => cancelled = true),
      ]);
      if (cancelled) {
        throw DioException.requestCancelled(
          requestOptions: options,
          reason: 'cancelled',
        );
      }
    }
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    if (diskFull) {
      return ResponseBody(
        Stream<Uint8List>.error(
          const FileSystemException(
            'Write failed',
            'surah.mp3.part',
            OSError('No space left on device', 28),
          ),
        ),
        200,
      );
    }
    return ResponseBody.fromBytes(
      audio,
      200,
      headers: {
        Headers.contentLengthHeader: ['${audio.length}'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Directory root;
  late _FakeAdapter adapter;
  late SurahDownloadsLocalDataSource local;
  late SurahDownloadsRepoImpl repo;

  Directory reciterFolder(int reciterId) => Directory(
    '${root.path}/${SurahDownloadsLocalDataSource.folder}/$reciterId',
  );

  List<String> filesOf(int reciterId) {
    final folder = reciterFolder(reciterId);
    if (!folder.existsSync()) return const [];
    return [
      for (final file in folder.listSync())
        file.path.split(Platform.pathSeparator).last,
    ]..sort();
  }

  setUp(() {
    root = Directory.systemTemp.createTempSync('surah_downloads_test');
    adapter = _FakeAdapter();
    local = SurahDownloadsLocalDataSource(
      Dio()..httpClientAdapter = adapter,
      root: () async => root,
    );
    repo = SurahDownloadsRepoImpl(local);
  });

  tearDown(() => root.deleteSync(recursive: true));

  test('saves a surah on the device, to play from a file URL', () async {
    final result = await repo.download(surahAudio(18));

    final saved = (result as ApiSuccess<DownloadedSurah>).data;
    final file = File.fromUri(Uri.parse(saved.url));
    expect(adapter.urls.single, 'https://audio.test/1/18.mp3');
    expect(saved.url, startsWith('file://'));
    expect(file.readAsBytesSync(), _FakeAdapter.audio);
    expect(saved.sizeBytes, _FakeAdapter.audio.length);
  });

  test('lists what was saved, with its names, after a restart', () async {
    await repo.download(surahAudio(36));
    final restarted = SurahDownloadsRepoImpl(
      SurahDownloadsLocalDataSource(Dio(), root: () async => root),
    );

    final listed = (await restarted.getDownloads() as ApiSuccess).data;
    final found = (await restarted.getDownload(36, 1) as ApiSuccess).data;

    expect(listed, hasLength(1));
    expect(found, isA<DownloadedSurah>());
    expect(found!.surahNameArabic, 'سورة 36');
    expect(found.surahNameEnglish, 'Surah 36');
  });

  test('reports progress as a share of the file', () async {
    final reported = <double?>[];

    await repo.download(surahAudio(1), onProgress: reported.add);

    expect(reported, isNotEmpty);
    expect(reported.last, 1.0);
  });

  test('a surah already saved is never fetched again', () async {
    await repo.download(surahAudio(2));
    await repo.download(surahAudio(2));

    expect(adapter.urls, hasLength(1));
  });

  test('a failed download leaves nothing on the device', () async {
    adapter.offline = true;

    final result = await repo.download(surahAudio(2));

    expect((result as ApiFailure).failure, isA<NetworkFailure>());
    expect(filesOf(1), isEmpty);
    expect((await repo.getDownload(2, 1) as ApiSuccess).data, isNull);
  });

  test('a cancelled download leaves nothing on the device', () async {
    adapter.gate = Completer<void>();

    final download = repo.download(surahAudio(2));
    await Future<void>.delayed(Duration.zero);
    repo.cancel(2, 1);
    final result = await download;

    expect(result, isA<ApiFailure<DownloadedSurah>>());
    expect(filesOf(1), isEmpty);
  });

  test('a download called off before it started fetches nothing', () async {
    final result = await repo.download(surahAudio(2), isCancelled: () => true);

    expect(result, isA<ApiFailure<DownloadedSurah>>());
    expect(adapter.urls, isEmpty);
    expect(filesOf(1), isEmpty);
  });

  test('says the device is full when the file cannot be written', () async {
    adapter.diskFull = true;

    final result = await repo.download(surahAudio(2));

    expect((result as ApiFailure).failure.message, FailureMessages.storageFull);
    expect(filesOf(1), isEmpty);
  });

  test(
    'a download that cannot be read never hides the others',
    () async {
      await repo.download(surahAudio(1));
      await repo.download(surahAudio(2));
      // Unreadable to the app, as after a faulty restore.
      final names = '${reciterFolder(1).path}/2.json';
      Process.runSync('chmod', ['000', names]);
      addTearDown(() => Process.runSync('chmod', ['644', names]));

      final listed = await repo.getDownloads();

      expect(
        (listed as ApiSuccess<List<DownloadedSurah>>).data.map(
          (download) => download.surahNumber,
        ),
        contains(1),
      );
    },
    skip: Platform.isWindows,
  );

  test('refuses an address that is not https', () async {
    final audio = SurahAudio(
      surahNumber: 3,
      surahNameArabic: 'آل عمران',
      surahNameEnglish: 'Ali Imran',
      reciter: alafasy,
      fullSurahUrl: 'http://audio.test/1/3.mp3',
      ayahs: const [],
    );

    final result = await repo.download(audio);

    expect(
      (result as ApiFailure).failure.message,
      FailureMessages.audioUnavailable,
    );
    expect(adapter.urls, isEmpty);
  });

  test('removes a surah from the device', () async {
    await repo.download(surahAudio(112));

    final result = await repo.delete(112, 1);

    expect(result, isA<ApiSuccess<void>>());
    expect(filesOf(1), isEmpty);
    expect((await repo.getDownloads() as ApiSuccess).data, isEmpty);
  });

  test('clears away what a download cut short left behind', () async {
    reciterFolder(1).createSync(recursive: true);
    File('${reciterFolder(1).path}/5.mp3.part').writeAsBytesSync([1, 2]);
    File('${reciterFolder(1).path}/6.json').writeAsStringSync('{}');

    final listed = (await repo.getDownloads() as ApiSuccess).data;

    expect(listed, isEmpty);
    expect(filesOf(1), isEmpty);
  });
}
