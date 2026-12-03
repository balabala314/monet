import 'package:monet/monet.dart';
import 'package:test/test.dart';

void main() {
  group('parseColor', () {
    test('parses six-digit hex with and without a hash', () {
      expect(parseColor('#6750A4'), 0xFF6750A4);
      expect(parseColor('6750a4'), 0xFF6750A4);
      expect(parseColor('0xFF6750A4'), 0xFF6750A4);
    });

    test('expands three-digit hex', () {
      expect(parseColor('#abc'), 0xFFAABBCC);
    });

    test('parses rgb()', () {
      expect(parseColor('rgb(103, 80, 164)'), 0xFF6750A4);
      expect(parseColor('rgba(103, 80, 164, 0.5)'), 0xFF6750A4);
    });

    test('parses common color names', () {
      expect(parseColor('purple'), 0xFF800080);
      expect(parseColor('Deep Purple'), 0xFF673AB7);
    });

    test('rejects malformed input', () {
      expect(() => parseColor('nope'), throwsFormatException);
      expect(() => parseColor('#12345'), throwsFormatException);
      expect(() => parseColor('rgb(300, 0, 0)'), throwsFormatException);
    });
  });

  group('color formatting', () {
    test('formats hex and rgb', () {
      expect(colorToHex(0xFF6750A4), '#6750A4');
      expect(colorToRgb(0xFF6750A4), 'rgb(103, 80, 164)');
      expect(colorToArgbLiteral(0xFF6750A4), '0xFF6750A4');
    });

    test('reports HCT', () {
      final hct = colorToHctJson(0xFF6750A4);
      expect(hct['hue'] as num, closeTo(299, 2));
      expect(hct['chroma'] as num, closeTo(48, 2));
      expect(hct['tone'] as num, closeTo(40, 2));
    });
  });

  group('option parsing', () {
    test('accepts variant spellings', () {
      expect(parseVariant('tonalSpot'), Variant.tonalSpot);
      expect(parseVariant('tonal-spot'), Variant.tonalSpot);
      expect(parseVariant('TONAL SPOT'), Variant.tonalSpot);
      expect(parseVariant('fruit_salad'), Variant.fruitSalad);
    });

    test('accepts spec years', () {
      expect(parseSpecVersion('2021'), SpecVersion.spec2021);
      expect(parseSpecVersion('spec2025'), SpecVersion.spec2025);
    });

    test('accepts named and numeric contrast levels', () {
      expect(parseContrast('high'), 1);
      expect(parseContrast('-0.5'), -0.5);
      expect(() => parseContrast('2'), throwsFormatException);
    });

    test('parses tone lists', () {
      expect(parseTones('0, 50,100'), [0, 50, 100]);
      expect(() => parseTones('101'), throwsFormatException);
    });
  });
}
