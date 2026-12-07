import 'package:mishkat_almasabih/core/helpers/arabic_surah_name.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

import '../../domain/entities/surah_download.dart';

/// A downloaded surah's file and what is written beside it, so it plays
/// offline under its name.
class DownloadedSurahModel {
  final int surah;
  final int reciterId;
  final String nameArabic;
  final String nameEnglish;

  /// Where the file is on the device; not part of the JSON.
  final String path;

  /// The file's size; not part of the JSON.
  final int sizeBytes;

  const DownloadedSurahModel({
    required this.surah,
    required this.reciterId,
    required this.nameArabic,
    required this.nameEnglish,
    required this.path,
    required this.sizeBytes,
  });

  /// [json] as [toJson] wrote it, for the file at [path] of [sizeBytes].
  factory DownloadedSurahModel.fromJson(
    Map<String, dynamic> json, {
    required String path,
    required int sizeBytes,
  }) => DownloadedSurahModel(
    surah: json.integer('surah'),
    reciterId: json.integer('reciter_id'),
    nameArabic: json.stringOr('name_arabic'),
    nameEnglish: json.stringOr('name_english'),
    path: path,
    sizeBytes: sizeBytes,
  );

  Map<String, dynamic> toJson() => {
    'surah': surah,
    'reciter_id': reciterId,
    'name_arabic': nameArabic,
    'name_english': nameEnglish,
  };

  DownloadedSurah toEntity() => DownloadedSurah(
    surahNumber: surah,
    reciterId: reciterId,
    surahNameArabic: bareArabicSurahName(nameArabic),
    surahNameEnglish: nameEnglish,
    url: Uri.file(path).toString(),
    sizeBytes: sizeBytes,
  );
}
