import 'package:calendorg/entities/org_scan/org_scanner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseSection', () {
    test('should calculate correct levels', () {
      final markup = Stream.fromIterable(const [
        '* TODO This is a title <2026-10-08 Thu 23:12> :abc:',
        '** WAIT Review Pull Request #14',
        '*** DONE Call Mom',
        '****** DONE Bake cake',
      ]);

      expect(
        markup.map((m) => parseSection(m).level),
        emitsInOrder([1, 2, 3, 6]),
      );
    });
  });
}
