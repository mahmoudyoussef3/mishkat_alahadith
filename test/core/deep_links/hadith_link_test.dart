import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/deep_links/hadith_link.dart';

void main() {
  group('HadithLink.parseId', () {
    test('extracts from https /api/hadith/<id>', () {
      final uri = Uri.parse('https://api.hadith-shareef.com/api/hadith/123');
      expect(HadithLink.parseId(uri), '123');
    });

    test('extracts from https /hadith/<id>', () {
      final uri = Uri.parse('https://api.hadith-shareef.com/hadith/ABC');
      expect(HadithLink.parseId(uri), 'ABC');
    });

    test('extracts from query parameter id', () {
      final uri = Uri.parse('https://api.hadith-shareef.com/api/hadith?id=999');
      expect(HadithLink.parseId(uri), '999');
    });

    test('extracts from custom scheme mishkat://hadith/<id>', () {
      final uri = Uri.parse('mishkat://hadith/777');
      expect(HadithLink.parseId(uri), '777');
    });

    test('extracts from custom scheme mishkat://hadith/api/hadith/<id>', () {
      final uri = Uri.parse('mishkat://hadith/api/hadith/555');
      expect(HadithLink.parseId(uri), '555');
    });

    test('skips reserved segments in mishkat://hadith/api/<id>', () {
      final uri = Uri.parse('mishkat://hadith/api/123');
      expect(HadithLink.parseId(uri), '123');
    });

    test('returns null when no id exists', () {
      final uri = Uri.parse('mishkat://hadith');
      expect(HadithLink.parseId(uri), isNull);
    });

    test('returns null when the only segment is reserved', () {
      final uri = Uri.parse('mishkat://hadith/hadith');
      expect(HadithLink.parseId(uri), isNull);
    });

    test('strips a trailing non-breaking space copied with the link', () {
      final uri = Uri.parse(
        'https://api.hadith-shareef.com/api/hadith/123%C2%A0',
      );
      expect(HadithLink.parseId(uri), '123');
    });

    test('ignores links on other hosts', () {
      final uri = Uri.parse('https://evil.example.com/api/hadith/123');
      expect(HadithLink.parseId(uri), isNull);
    });

    test('ignores plain http links', () {
      final uri = Uri.parse('http://api.hadith-shareef.com/api/hadith/123');
      expect(HadithLink.parseId(uri), isNull);
    });

    test('ignores api paths that are not a hadith', () {
      final uri = Uri.parse(
        'https://api.hadith-shareef.com/api/uploads/avatars/default.jpg',
      );
      expect(HadithLink.parseId(uri), isNull);
    });

    test('rejects ids with characters outside the allowed set', () {
      final uri = Uri.parse(
        'https://api.hadith-shareef.com/api/hadith/1%3Cscript%3E',
      );
      expect(HadithLink.parseId(uri), isNull);
    });

    test('rejects ids longer than 64 characters', () {
      final uri = Uri.parse(
        'https://api.hadith-shareef.com/api/hadith/${'1' * 65}',
      );
      expect(HadithLink.parseId(uri), isNull);
    });

    test('returns null for path encoding that is not valid UTF-8', () {
      final uri = Uri.parse('https://api.hadith-shareef.com/api/hadith/%FF');
      expect(HadithLink.parseId(uri), isNull);
    });

    test('returns null for query encoding that is not valid UTF-8', () {
      final uri = Uri.parse('https://api.hadith-shareef.com/api/hadith?id=%FF');
      expect(HadithLink.parseId(uri), isNull);
    });
  });

  group('HadithLink.build', () {
    test('builds the https link the app is registered for', () {
      expect(
        HadithLink.build('3062').toString(),
        'https://api.hadith-shareef.com/api/hadith/3062',
      );
    });

    test('trims surrounding whitespace from the id', () {
      expect(
        HadithLink.build(' 3062 ').toString(),
        'https://api.hadith-shareef.com/api/hadith/3062',
      );
    });

    test('returns null for an id the receiver could not read back', () {
      expect(HadithLink.build(''), isNull);
      expect(HadithLink.build('12 34'), isNull);
      expect(HadithLink.build('١٢٣'), isNull);
      expect(HadithLink.build('hadith'), isNull);
    });

    test('round-trips through parseId', () {
      expect(HadithLink.parseId(HadithLink.build('3062')!), '3062');
    });
  });
  group('HadithLink.buildBook', () {
    test('builds a link under the path the app is registered for', () {
      expect(
        HadithLink.buildBook(
          bookSlug: 'sahih-bukhari',
          chapterNumber: '2',
          hadithNumber: '9',
        ).toString(),
        'https://api.hadith-shareef.com/api/hadith/book/sahih-bukhari/2/9',
      );
    });

    test('trims surrounding whitespace from each part', () {
      expect(
        HadithLink.buildBook(
          bookSlug: ' riyad_assalihin ',
          chapterNumber: ' 1 ',
          hadithNumber: ' 41070 ',
        ).toString(),
        'https://api.hadith-shareef.com/api/hadith/book/riyad_assalihin/1/41070',
      );
    });

    test('returns null when the book slug is missing', () {
      expect(
        HadithLink.buildBook(
          bookSlug: '',
          chapterNumber: '2',
          hadithNumber: '9',
        ),
        isNull,
      );
    });

    test('returns null when the chapter is not a number', () {
      expect(
        HadithLink.buildBook(
          bookSlug: 'sahih-bukhari',
          chapterNumber: 'null',
          hadithNumber: '9',
        ),
        isNull,
      );
    });

    test('returns null when the hadith number is missing', () {
      expect(
        HadithLink.buildBook(
          bookSlug: 'sahih-bukhari',
          chapterNumber: '2',
          hadithNumber: '',
        ),
        isNull,
      );
    });

    test('returns null when a missing hadith number was written as "null"', () {
      expect(
        HadithLink.buildBook(
          bookSlug: 'sahih-bukhari',
          chapterNumber: '2',
          hadithNumber: 'null',
        ),
        isNull,
      );
    });

    test('returns null for a part that could climb the API path', () {
      expect(
        HadithLink.buildBook(
          bookSlug: '..',
          chapterNumber: '2',
          hadithNumber: '9',
        ),
        isNull,
      );
      expect(
        HadithLink.buildBook(
          bookSlug: 'sahih-bukhari',
          chapterNumber: '2',
          hadithNumber: '..',
        ),
        isNull,
      );
    });

    test('round-trips through parse', () {
      final link = HadithLink.buildBook(
        bookSlug: 'sahih-muslim',
        chapterNumber: '1',
        hadithNumber: '8a',
      );

      expect(
        HadithLink.parse(link!),
        isA<BookHadithLink>()
            .having((t) => t.bookSlug, 'bookSlug', 'sahih-muslim')
            .having((t) => t.chapterNumber, 'chapterNumber', '1')
            .having((t) => t.hadithNumber, 'hadithNumber', '8a'),
      );
    });
  });

  group('HadithLink.buildCollection', () {
    test('builds a link under the path the app is registered for', () {
      expect(
        HadithLink.buildCollection(
          collection: 'tirmidhi',
          number: '2787.2',
        ).toString(),
        'https://api.hadith-shareef.com/api/hadith/collection/tirmidhi/2787.2',
      );
    });

    test('returns null when the collection is missing', () {
      expect(HadithLink.buildCollection(collection: '', number: '7'), isNull);
    });

    test('returns null for a number that could climb the API path', () {
      expect(
        HadithLink.buildCollection(collection: 'bukhari', number: '..'),
        isNull,
      );
    });

    test('round-trips through parse', () {
      final link = HadithLink.buildCollection(
        collection: 'bukhari',
        number: '7',
      );

      expect(
        HadithLink.parse(link!),
        isA<CollectionHadithLink>()
            .having((t) => t.collection, 'collection', 'bukhari')
            .having((t) => t.number, 'number', '7'),
      );
    });
  });

  group('HadithLink.parse', () {
    test('reads an explained hadith link', () {
      final uri = Uri.parse('https://api.hadith-shareef.com/api/hadith/3062');

      expect(
        HadithLink.parse(uri),
        isA<ExplainedHadithLink>().having((t) => t.id, 'id', '3062'),
      );
    });

    test('reads a book link opened through the custom scheme', () {
      final uri = Uri.parse('mishkat://hadith/book/sahih-bukhari/2/9');

      expect(
        HadithLink.parse(uri),
        isA<BookHadithLink>().having(
          (t) => t.hadithNumber,
          'hadithNumber',
          '9',
        ),
      );
    });

    test('rejects a book link with a part missing', () {
      final uri = Uri.parse(
        'https://api.hadith-shareef.com/api/hadith/book/sahih-bukhari/9',
      );

      expect(HadithLink.parse(uri), isNull);
    });

    test('does not read a malformed book link as an explained id', () {
      final uri = Uri.parse('mishkat://hadith/book/sahih-bukhari/9');

      expect(HadithLink.parse(uri), isNull);
    });

    test('rejects a collection link with an extra part', () {
      final uri = Uri.parse(
        'https://api.hadith-shareef.com/api/hadith/collection/bukhari/7/8',
      );

      expect(HadithLink.parse(uri), isNull);
    });

    test('rejects a book link on another host', () {
      final uri = Uri.parse(
        'https://evil.example.com/api/hadith/book/sahih-bukhari/2/9',
      );

      expect(HadithLink.parse(uri), isNull);
    });

    test('parseId ignores book links', () {
      final uri = Uri.parse(
        'https://api.hadith-shareef.com/api/hadith/book/sahih-bukhari/2/9',
      );

      expect(HadithLink.parseId(uri), isNull);
    });
  });
}
