/// Which recitation a download is: one surah by one reciter.
typedef SurahDownloadKey = ({int surah, int reciterId});

/// A surah's whole-surah recitation by one reciter, kept on the device so it
/// plays without a connection.
class DownloadedSurah {
  final int surahNumber;
  final int reciterId;
  final String surahNameArabic;
  final String surahNameEnglish;

  /// The file on the device, as a `file:` URL the player opens.
  final String url;
  final int sizeBytes;

  const DownloadedSurah({
    required this.surahNumber,
    required this.reciterId,
    required this.surahNameArabic,
    required this.surahNameEnglish,
    required this.url,
    required this.sizeBytes,
  });

  SurahDownloadKey get key => (surah: surahNumber, reciterId: reciterId);

  @override
  bool operator ==(Object other) =>
      other is DownloadedSurah &&
      other.surahNumber == surahNumber &&
      other.reciterId == reciterId &&
      other.url == url &&
      other.sizeBytes == sizeBytes;

  @override
  int get hashCode => Object.hash(surahNumber, reciterId, url, sizeBytes);
}
