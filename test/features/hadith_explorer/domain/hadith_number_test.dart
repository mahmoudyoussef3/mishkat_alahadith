import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/hadith_number.dart';

void main() {
  HadithNumber parse(String raw) => HadithNumber.tryParse(raw)!;

  group('reading', () {
    test('reads a whole number', () {
      expect(parse('7').text, '7');
    });

    test('reads a decimal number', () {
      expect(parse('2787.2').text, '2787.2');
    });

    test('drops leading zeros', () {
      expect(parse('007').text, '7');
    });

    test('drops trailing decimal zeros', () {
      expect(parse('2787.20').text, '2787.2');
    });

    test('reads 12.0 as 12', () {
      expect(parse('12.0').isWhole, isTrue);
    });

    test('trims spaces', () {
      expect(parse(' 12 ').text, '12');
    });

    test('refuses 0', () {
      expect(HadithNumber.tryParse('0'), isNull);
    });

    test('refuses text that is not a number', () {
      expect(HadithNumber.tryParse('12a'), isNull);
    });

    test('refuses a negative number', () {
      expect(HadithNumber.tryParse('-3'), isNull);
    });

    test('refuses a number longer than the service takes', () {
      expect(HadithNumber.tryParse('1234567'), isNull);
    });
  });

  group('stepping', () {
    test('steps back one from a whole number', () {
      expect(parse('7').previous, 6);
    });

    test('cannot step back from the first hadith', () {
      expect(parse('1').previous, isNull);
    });

    test('steps back from a decimal number to its whole part', () {
      expect(parse('2787.2').previous, 2787);
    });

    test('steps on one from a whole number', () {
      expect(parse('7').nextWithin(null), 8);
    });

    test('steps on from a decimal number past its whole part', () {
      expect(parse('2787.2').nextWithin(null), 2788);
    });

    test('cannot step past the collection size', () {
      expect(parse('42').nextWithin(42), isNull);
    });

    test('steps up to the collection size', () {
      expect(parse('41').nextWithin(42), 42);
    });
  });
}
