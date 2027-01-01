import 'package:flutter_test/flutter_test.dart';
import 'package:privacy_lens/detect.dart';

void main() {
  test('handles spaced OCR words and mobile formats', () {
    for (final pair in {
      '+91 98765 43210': 'Phone',
      '98765 43210': 'Phone',
      'ABCDE 1234 F': 'PAN',
      'alex @ example . org': 'Email',
      '192 . 168 . 0 . 1': 'IP address',
    }.entries) {
      var x = 0;
      final hits = detect([
        [
          for (final w in pair.key.split(' ')) [w, x, 0, x += 20, 14],
        ],
      ]);
      expect(hits.single.label, pair.value);
      expect(hits.single.rect.right, x + 5);
    }
  });
  test('covers complete grouped card and excludes label', () {
    final hits = detect([
      [
        ['Card', 0, 0, 20, 10],
        ['4242', 40, 0, 60, 10],
        ['4242', 70, 0, 90, 10],
        ['4242', 100, 0, 120, 10],
        ['4242', 130, 0, 150, 10],
      ],
    ]);
    expect(hits.single.label, 'Card');
    expect(hits.single.rect.left, 35);
    expect(hits.single.rect.right, 155);
  });
  test('recognizes supported patterns and skips ordinary text', () {
    final hits = detect([
      for (final value in [
        'alex@example.com',
        'ABCDE1234F',
        '192.168.1.25',
        '9876543210',
        '1234 5678 9012',
        'Alex Morgan',
      ])
        [
          [value, 0, 0, 50, 20],
        ],
    ]);
    expect(hits.map((m) => m.label), [
      'Email',
      'PAN',
      'IP address',
      'Phone',
      'Aadhaar',
    ]);
  });
}
