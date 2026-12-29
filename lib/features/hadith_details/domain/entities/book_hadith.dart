/// A hadith of a library book, found from a shared link.
class BookHadith {
  final String bookSlug;
  final String chapterNumber;

  /// Its number in a book read from the server, or its id in a local one.
  final String hadithNumber;
  final String text;

  /// Whether the book is one of the local books, read hadith by hadith id.
  final bool isLocal;

  /// The book's name as the server gives it: English for a book read from
  /// the server (`Sahih Bukhari`), Arabic for a local one.
  final String? bookName;
  final String? authorDeath;
  final String? chapterName;
  final String? grade;

  const BookHadith({
    required this.bookSlug,
    required this.chapterNumber,
    required this.hadithNumber,
    required this.text,
    required this.isLocal,
    this.bookName,
    this.authorDeath,
    this.chapterName,
    this.grade,
  });
}
