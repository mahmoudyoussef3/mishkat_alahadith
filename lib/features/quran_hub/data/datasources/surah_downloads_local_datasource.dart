import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

import '../models/downloaded_surah_model.dart';

/// Whole-surah recitations saved on the device, each as
/// `quran_audio/{reciter}/{surah}.mp3` with its names in a `.json` beside
/// it. Kept with the app's support files rather than its cache, so the
/// system never clears what the listener chose to keep.
class SurahDownloadsLocalDataSource {
  static const String folder = 'quran_audio';

  final Dio _dio;
  final Future<Directory> Function() _root;

  /// The downloads under way, by [_keyOf].
  final Map<String, ({Future<DownloadedSurahModel> file, CancelToken cancel})>
  _downloads = {};

  /// [_dio] must carry no app headers: the recitations come from third
  /// parties, which have no business seeing the user's session token.
  SurahDownloadsLocalDataSource(this._dio, {Future<Directory> Function()? root})
    : _root = root ?? getApplicationSupportDirectory;

  /// Every surah saved whole. Clears away what downloads cut short — by the
  /// app being closed, say — left behind.
  Future<List<DownloadedSurahModel>> list() async {
    final base = await _base();
    if (!await base.exists()) return const [];
    final saved = <DownloadedSurahModel>[];
    await for (final reciterFolder in base.list()) {
      if (reciterFolder is! Directory) continue;
      final reciterId = int.tryParse(_nameOf(reciterFolder.path));
      if (reciterId == null) continue;
      await for (final entry in reciterFolder.list()) {
        if (entry is! File || !entry.path.endsWith('.mp3')) continue;
        final surah = int.tryParse(_nameOf(entry.path).split('.').first);
        if (surah == null) continue;
        final model = await find(surah, reciterId);
        if (model != null) saved.add(model);
      }
      await _clearLeftovers(reciterFolder, reciterId);
    }
    saved.sort(
      (a, b) =>
          a.surah != b.surah
              ? a.surah.compareTo(b.surah)
              : a.reciterId.compareTo(b.reciterId),
    );
    return saved;
  }

  /// [surah] by [reciterId] when saved whole; null otherwise.
  Future<DownloadedSurahModel?> find(int surah, int reciterId) async {
    final (audio, names) = await _filesOf(surah, reciterId);
    try {
      if (!await audio.exists() || !await names.exists()) return null;
      final size = await audio.length();
      if (size == 0) return null;
      final json = jsonDecode(await names.readAsString());
      if (json is! Map<String, dynamic>) return null;
      final model = DownloadedSurahModel.fromJson(
        json,
        path: audio.path,
        sizeBytes: size,
      );
      return model.surah == surah && model.reciterId == reciterId
          ? model
          : null;
    } on FormatException catch (error) {
      log('Downloaded surah $reciterId/$surah unreadable', error: error);
      return null;
    } on FileSystemException catch (error) {
      // One file that cannot be read never hides the other downloads.
      log('Downloaded surah $reciterId/$surah unreadable', error: error);
      return null;
    }
  }

  /// Saves the file at [url] as [surah] by [reciterId], telling
  /// [onProgress] the bytes received and the total, -1 when unknown. A
  /// second call while it downloads shares the first. Starts nothing when
  /// [isCancelled] says it was called off before it could be cancelled.
  ///
  /// Throws [ArgumentError] for anything but an https [url], and
  /// [DioException] when the download fails or is cancelled.
  Future<DownloadedSurahModel> download({
    required int surah,
    required int reciterId,
    required String nameArabic,
    required String nameEnglish,
    required String url,
    void Function(int received, int total)? onProgress,
    bool Function()? isCancelled,
  }) async {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw ArgumentError.value(url, 'url', 'Not an https address');
    }
    final key = _keyOf(surah, reciterId);
    for (
      var pending = _downloads[key];
      pending != null;
      pending = _downloads[key]
    ) {
      if (!pending.cancel.isCancelled) return pending.file;
      // Cancelled but still clearing its partial file away: let it, so
      // the two never write the same file at once.
      await pending.file.then((_) {}, onError: (_) {});
    }
    // Checked as the download is registered, with nothing awaited between:
    // from here on, [cancel] reaches it.
    if (isCancelled?.call() ?? false) {
      throw DioException.requestCancelled(
        requestOptions: RequestOptions(path: url),
        reason: 'Called off before it started',
      );
    }

    final cancel = CancelToken();
    // A block body: an arrow would hand whenComplete the removed entry's
    // future — this very download — and it would wait on itself forever.
    final file = _fetch(
      surah: surah,
      reciterId: reciterId,
      nameArabic: nameArabic,
      nameEnglish: nameEnglish,
      url: url,
      cancel: cancel,
      onProgress: onProgress,
    ).whenComplete(() {
      if (_downloads[key]?.cancel == cancel) _downloads.remove(key);
    });
    _downloads[key] = (file: file, cancel: cancel);
    return file;
  }

  /// Abandons the download of [surah] by [reciterId], if one is under way.
  void cancel(int surah, int reciterId) =>
      _downloads[_keyOf(surah, reciterId)]?.cancel.cancel();

  /// Removes [surah] by [reciterId] from the device, cancelling its
  /// download first if one is under way.
  Future<void> delete(int surah, int reciterId) async {
    final pending = _downloads[_keyOf(surah, reciterId)];
    if (pending != null) {
      pending.cancel.cancel();
      await pending.file.then((_) {}, onError: (_) {});
    }
    final (audio, names) = await _filesOf(surah, reciterId);
    // The audio first: without it the names alone are never listed.
    if (await audio.exists()) await audio.delete();
    if (await names.exists()) await names.delete();
  }

  Future<DownloadedSurahModel> _fetch({
    required int surah,
    required int reciterId,
    required String nameArabic,
    required String nameEnglish,
    required String url,
    required CancelToken cancel,
    void Function(int received, int total)? onProgress,
  }) async {
    final saved = await find(surah, reciterId);
    if (saved != null) return saved;

    final (audio, names) = await _filesOf(surah, reciterId);
    await audio.parent.create(recursive: true);
    // Written beside the final name and moved into place only once whole,
    // so a dropped connection never leaves half a surah to be played.
    final partial = File('${audio.path}.part');
    try {
      await _dio.download(
        url,
        partial.path,
        cancelToken: cancel,
        onReceiveProgress: onProgress,
      );
      final model = DownloadedSurahModel(
        surah: surah,
        reciterId: reciterId,
        nameArabic: nameArabic,
        nameEnglish: nameEnglish,
        path: audio.path,
        sizeBytes: await partial.length(),
      );
      // The names before the audio: the audio's arrival is what makes the
      // surah count as saved.
      await names.writeAsString(jsonEncode(model.toJson()), flush: true);
      await partial.rename(audio.path);
      return model;
    } catch (_) {
      if (await partial.exists()) await partial.delete();
      rethrow;
    }
  }

  /// Removes, from [reciterFolder], the partial files of downloads no
  /// longer under way and names left without their audio.
  Future<void> _clearLeftovers(Directory reciterFolder, int reciterId) async {
    await for (final entry in reciterFolder.list()) {
      if (entry is! File) continue;
      final name = _nameOf(entry.path);
      final surah = int.tryParse(name.split('.').first);
      if (surah == null || _downloads.containsKey(_keyOf(surah, reciterId))) {
        continue;
      }
      final leftover =
          name.endsWith('.part') ||
          (name.endsWith('.json') &&
              !await File('${reciterFolder.path}/$surah.mp3').exists());
      if (leftover) {
        try {
          await entry.delete();
        } on FileSystemException catch (error) {
          log('Could not clear ${entry.path}', error: error);
        }
      }
    }
  }

  Future<(File audio, File names)> _filesOf(int surah, int reciterId) async {
    final directory = '${(await _base()).path}/$reciterId';
    return (File('$directory/$surah.mp3'), File('$directory/$surah.json'));
  }

  Future<Directory> _base() async =>
      Directory('${(await _root()).path}/$folder');

  static String _keyOf(int surah, int reciterId) => '$reciterId/$surah';

  static String _nameOf(String path) => path.split(Platform.pathSeparator).last;
}
