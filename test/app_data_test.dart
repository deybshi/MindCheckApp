import 'package:flutter_test/flutter_test.dart';
import 'package:mindcheck/main.dart';

void main() {
  test('dayKey formats dates with two-digit month and day', () {
    expect(dayKey(DateTime(2026, 3, 7)), '2026-03-07');
  });

  test('moodById returns the matching mood or null', () {
    expect(moodById('calm')?.score, 4);
    expect(moodById('unknown'), isNull);
  });
}
