import 'package:calendorg/entities/org_scan/org_scanner.dart';
import 'package:flutter_test/flutter_test.dart';

const todoStates = ['TODO', 'WAIT', 'DONE'];

void main() {
  group('parseSection', () {
    group('invalid headline', () {
      invalidHeadline(' * item');
      invalidHeadline('*bold*');
      invalidHeadline('*');
    });
    test('should calculate correct levels', () {
      final markup = Stream.fromIterable(const [
        '* TODO This is a title <2026-10-08 Thu 23:12> :abc:',
        '** WAIT Review Pull Request #14',
        '*** DONE Call Mom',
        '*** ',
        '****** DONE Bake cake',
      ]);

      expect(
        markup.map((m) => parseSection(m, todoStates)?.level),
        emitsInOrder([1, 2, 3, 3, 6]),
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
        markup.map((m) => parseSection(m, todoStates)?.keyword),
        emitsInOrder(['TODO', 'WAIT', 'DONE', isNull, isNull, isNull]),
      );
    });
  });
}

void invalidHeadline(String markup) {
  test('should return null for $markup', () {
    expect(parseSection(markup, todoStates), isNull);
  });
}
