/// Route arguments of the Quran hub's screens.
library;

class ReciterArgs {
  final int reciterId;

  const ReciterArgs(this.reciterId);
}

class AyahStudyArgs {
  final int surah;
  final int ayah;

  const AyahStudyArgs(this.surah, this.ayah);
}

class SurahCollectionArgs {
  final String collectionId;

  const SurahCollectionArgs(this.collectionId);
}

class JuzArgs {
  final int juz;

  const JuzArgs(this.juz);
}

class SurahStudyArgs {
  final int surahNumber;

  /// A tafsir source key, for the tafsir reader.
  final String? sourceKey;

  const SurahStudyArgs(this.surahNumber, {this.sourceKey});
}
