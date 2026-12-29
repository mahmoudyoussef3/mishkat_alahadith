/// What a hadith link opens.
sealed class HadithLinkTarget {
  const HadithLinkTarget();
}

/// An explained hadith, by its id: `…/api/hadith/<id>`.
final class ExplainedHadithLink extends HadithLinkTarget {
  final String id;

  const ExplainedHadithLink(this.id);
}

/// A hadith of a library book:
/// `…/api/hadith/book/<bookSlug>/<chapterNumber>/<hadithNumber>`.
final class BookHadithLink extends HadithLinkTarget {
  final String bookSlug;
  final String chapterNumber;

  /// Its number in a book read from the server, or its id in a local one.
  final String hadithNumber;

  const BookHadithLink({
    required this.bookSlug,
    required this.chapterNumber,
    required this.hadithNumber,
  });
}

/// A hadith of a hadith explorer collection:
/// `…/api/hadith/collection/<collection>/<number>`.
final class CollectionHadithLink extends HadithLinkTarget {
  final String collection;
  final String number;

  const CollectionHadithLink({required this.collection, required this.number});
}

/// The public hadith links: built when a hadith is shared, read back when the
/// OS opens the app with one.
abstract final class HadithLink {
  // Must match the host in AndroidManifest.xml, Runner.entitlements and the
  // server's assetlinks.json / apple-app-site-association files.
  static const String host = 'api.hadith-shareef.com';
  static const String _appScheme = 'mishkat';
  static const String _hadithSegment = 'hadith';
  static const String _bookSegment = 'book';
  static const String _collectionSegment = 'collection';
  static const Set<String> _reservedSegments = {
    'api',
    _hadithSegment,
    _bookSegment,
    _collectionSegment,
  };
  static final RegExp _validId = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

  // Book slugs, collection keys and numbers go into API paths, so each must
  // start with a letter or digit: never `.` or `..`.
  static final RegExp _validSlug = RegExp(r'^[A-Za-z0-9][A-Za-z0-9_-]{0,63}$');
  static final RegExp _validChapter = RegExp(r'^[0-9]{1,6}$');
  // A hadith number has a digit (`9`, `8a`, `2787.2`), so a null written
  // out as "null" is not one.
  static final RegExp _validNumber = RegExp(
    r'^(?=.*[0-9])[A-Za-z0-9][A-Za-z0-9._-]{0,31}$',
  );

  /// The link shared for the explained hadith [hadithId], or null when
  /// [parse] could not read it back on the receiving device.
  static Uri? build(String hadithId) {
    final id = hadithId.trim();
    if (!_isValidId(id)) return null;
    return _link([id]);
  }

  /// The link shared for a hadith of a library book, or null when [parse]
  /// could not read it back on the receiving device.
  static Uri? buildBook({
    required String bookSlug,
    required String chapterNumber,
    required String hadithNumber,
  }) {
    final target = _book([
      _bookSegment,
      bookSlug.trim(),
      chapterNumber.trim(),
      hadithNumber.trim(),
    ]);
    if (target == null) return null;
    return _link([
      _bookSegment,
      target.bookSlug,
      target.chapterNumber,
      target.hadithNumber,
    ]);
  }

  /// The link shared for a hadith of a hadith explorer collection, or null
  /// when [parse] could not read it back on the receiving device.
  static Uri? buildCollection({
    required String collection,
    required String number,
  }) {
    final target = _collection([
      _collectionSegment,
      collection.trim(),
      number.trim(),
    ]);
    if (target == null) return null;
    return _link([_collectionSegment, target.collection, target.number]);
  }

  /// What a link this app owns opens, or null for any other link or for one
  /// whose parts are not plain identifiers.
  static HadithLinkTarget? parse(Uri uri) {
    final isWebLink = uri.scheme == 'https' && uri.host == host;
    final isAppLink =
        uri.scheme == _appScheme &&
        (uri.host == _hadithSegment || uri.host == host);
    if (!isWebLink && !isAppLink) return null;

    try {
      final rest = _segmentsAfterHadith(uri);
      switch (rest.firstOrNull) {
        case _bookSegment:
          return _book(rest);
        case _collectionSegment:
          return _collection(rest);
      }

      final fromQuery = uri.queryParameters['id']?.trim();
      if (_isValidId(fromQuery)) return ExplainedHadithLink(fromQuery!);

      final fromPath = _idFromPath(uri)?.trim();
      return _isValidId(fromPath) ? ExplainedHadithLink(fromPath!) : null;
    } on FormatException {
      // Percent-encoding that is not valid UTF-8.
      return null;
    }
  }

  /// The id of an explained hadith link this app owns, or null for any other
  /// link.
  static String? parseId(Uri uri) => switch (parse(uri)) {
    ExplainedHadithLink(:final id) => id,
    _ => null,
  };

  static Uri _link(List<String> segments) => Uri(
    scheme: 'https',
    host: host,
    pathSegments: ['api', _hadithSegment, ...segments],
  );

  /// `book/<bookSlug>/<chapterNumber>/<hadithNumber>`.
  static BookHadithLink? _book(List<String> segments) {
    if (segments case [_, final slug, final chapter, final number]
        when _validSlug.hasMatch(slug) &&
            _validChapter.hasMatch(chapter) &&
            _validNumber.hasMatch(number)) {
      return BookHadithLink(
        bookSlug: slug,
        chapterNumber: chapter,
        hadithNumber: number,
      );
    }
    return null;
  }

  /// `collection/<collection>/<number>`.
  static CollectionHadithLink? _collection(List<String> segments) {
    if (segments case [_, final collection, final number]
        when _validSlug.hasMatch(collection) && _validNumber.hasMatch(number)) {
      return CollectionHadithLink(collection: collection, number: number);
    }
    return null;
  }

  static List<String> _segments(Uri uri) =>
      uri.pathSegments.map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

  /// The path after `hadith`: `…/hadith/<rest>` or `mishkat://hadith/<rest>`.
  static List<String> _segmentsAfterHadith(Uri uri) {
    final segments = _segments(uri);
    final hadithIndex = segments.indexOf(_hadithSegment);
    if (hadithIndex != -1) return segments.sublist(hadithIndex + 1);
    return uri.host == _hadithSegment ? segments : const [];
  }

  static String? _idFromPath(Uri uri) {
    final segments = _segments(uri);

    // …/hadith/<id>
    final hadithIndex = segments.indexOf(_hadithSegment);
    if (hadithIndex != -1 && hadithIndex + 1 < segments.length) {
      return segments[hadithIndex + 1];
    }

    // mishkat://hadith/<id>
    if (uri.host == _hadithSegment) {
      return segments.lastWhere(
        (s) => !_reservedSegments.contains(s),
        orElse: () => '',
      );
    }

    return null;
  }

  static bool _isValidId(String? value) =>
      value != null &&
      !_reservedSegments.contains(value) &&
      _validId.hasMatch(value);
}
