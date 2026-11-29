import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/ummah_hadith.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/hadith_failure_message.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/ui/hadith_collection_labels.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/ui/hadith_share_text.dart';

void main() {
  const hadith = UmmahHadith(
    id: 'bukhari-1',
    collection: 'bukhari',
    collectionName: 'Sahih al-Bukhari',
    number: '1',
    arabic: 'إنما الأعمال بالنيات',
    english: 'Actions are by intentions',
    grade: 'Sahih',
  );

  group('share text', () {
    test('holds the Arabic, the English and the reference', () {
      expect(
        hadithShareText(hadith),
        'إنما الأعمال بالنيات\n\n'
        'Actions are by intentions\n\n'
        'البخاري (Sahih al-Bukhari) — رقم ١',
      );
    });

    test('leaves out a text the source lacks', () {
      const english = UmmahHadith(
        id: 'tirmidhi-2787.2',
        collection: 'tirmidhi',
        collectionName: 'Jami at-Tirmidhi',
        number: '2787.2',
        english: 'Another chain',
      );

      expect(
        hadithShareText(english),
        'Another chain\n\nالترمذي (Jami at-Tirmidhi) — رقم ٢٧٨٧٫٢',
      );
    });
  });

  test('writes a decimal number with Arabic digits and mark', () {
    expect(arabicHadithNumber('2787.2'), '٢٧٨٧٫٢');
  });

  group('labels', () {
    test('names every collection in Arabic', () {
      expect(HadithCollectionLabels.shortName('abudawud'), 'أبو داود');
    });

    test('falls back for a collection it does not know', () {
      expect(
        HadithCollectionLabels.shortName('other', fallback: 'Other'),
        'Other',
      );
    });

    test('reads a mixed grading in Arabic', () {
      expect(HadithCollectionLabels.reliability('Hasan/Sahih'), 'حسن وصحيح');
    });

    test('keeps a grading it does not know as it is', () {
      expect(HadithCollectionLabels.reliability('Mixed'), 'Mixed');
    });
  });

  group('failure messages', () {
    test('passes an Arabic failure message on', () {
      expect(
        hadithFailureMessage(const NetworkFailure()),
        FailureMessages.noConnection,
      );
    });

    test('explains a refused request', () {
      expect(
        hadithFailureMessage(const ServerFailure(FailureMessages.server, 400)),
        isNot(FailureMessages.server),
      );
    });

    test('explains too many requests', () {
      expect(
        hadithFailureMessage(const ServerFailure(FailureMessages.server, 429)),
        contains('انتظر'),
      );
    });
  });
}
