import 'package:calendorg/entities/org_scan/org_scanner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const todoStates = ['TODO', 'WAIT', 'DONE'];
  group('parseSection', () {
    test('should calculate correct levels', () {
      final markup = Stream.fromIterable(const [
        '* TODO This is a title <2026-10-08 Thu 23:12> :abc:',
        '** WAIT Review Pull Request #14',
        '*** DONE Call Mom',
        '****** DONE Bake cake',
      ]);

      expect(
        markup.map((m) => parseSection(m, todoStates).level),
        emitsInOrder([1, 2, 3, 6]),
      );
    });
    test('should correctlt detect TODO states', () {
      final markup = Stream.fromIterable(const [
        '* TODO This is a title <2026-10-08 Thu 23:12> :abc:',
        '* WAIT Review Pull Request #14',
        '* DONE Call Mom',
        '* done Bake cake',
        '* wait for summer',
        '* NEXT a thing I want to do',
      ]);

      expect(
        markup.map((m) => parseSection(m, todoStates).keyword),
        emitsInOrder(['TODO', 'WAIT', 'DONE', isNull, isNull, isNull]),
      );
    });
  });
}
