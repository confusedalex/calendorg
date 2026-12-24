import 'package:calendorg/entities/org_entry/entry_edit.dart';
import 'package:calendorg/entities/org_entry/org_entry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:org_parser/org_parser.dart';

import '../../helpers/entries.dart';

void main() {
  OrgSimpleTimestamp stamp(String day) => OrgSimpleTimestamp(
    '<',
    (year: '2025', month: '05', day: day, dayName: null),
    null,
    [],
    '>',
  );

  String? applied(
    String markup,
    EntryEdit Function(OrgEntry entry) buildEdit, {
    int entry = 0,
  }) {
    final parsed = parseEntries(markup)[entry];
    return applyEntryEdit(markup, parsed, buildEdit(parsed));
  }

  group('applyEntryEdit', () {
    test('replaces a timestamp in the body', () {
      final markup = applied(
        '* Exam\n<2025-05-15>\n',
        (entry) => EntryEdit(
          oldTimestamp: entry.timestamps.first,
          newTimestamp: stamp('16'),
        ),
      );

      expect(markup, equals('* Exam\n<2025-05-16>\n'));
    });

    test('tells two identical timestamps apart by their position', () {
      final markup = applied(
        '* Exam\n<2025-05-15> and again <2025-05-15>\n',
        (entry) => EntryEdit(
          oldTimestamp: entry.timestamps[1],
          newTimestamp: stamp('16'),
        ),
      );

      expect(markup, '* Exam\n<2025-05-15> and again <2025-05-16>\n');
    });

    test('replaces the scheduled timestamp', () {
      final markup = applied(
        '* Exam\nSCHEDULED: <2025-05-15>\n',
        (entry) =>
            EntryEdit(oldTimestamp: entry.scheduled, newTimestamp: stamp('16')),
      );

      expect(markup, equals('* Exam\nSCHEDULED: <2025-05-16>\n'));
    });

    test('replaces the deadline next to a scheduled timestamp', () {
      final markup = applied(
        '* Exam\nSCHEDULED: <2025-05-15> DEADLINE: <2025-05-15>\n',
        (entry) =>
            EntryEdit(oldTimestamp: entry.deadline, newTimestamp: stamp('16')),
      );

      expect(
        markup,
        equals('* Exam\nSCHEDULED: <2025-05-15> DEADLINE: <2025-05-16>\n'),
      );
    });

    test('finds a timestamp that is equal but not identical', () {
      final markup = applied(
        '* Exam\n<2025-05-15>\n',
        (_) => EntryEdit(oldTimestamp: stamp('15'), newTimestamp: stamp('16')),
      );

      expect(markup, equals('* Exam\n<2025-05-16>\n'));
    });

    test('replaces the title', () {
      final markup = applied(
        '* Exam\n<2025-05-15>\n',
        (entry) => const EntryEdit(newTitle: 'History exam'),
      );

      expect(markup, equals('* History exam\n<2025-05-15>\n'));
    });

    test('keeps keyword, priority and tags', () {
      final markup = applied(
        '** TODO [#A] Exam   :school:\n<2025-05-15>\n',
        (entry) => const EntryEdit(newTitle: 'History exam'),
      );

      expect(markup, '** TODO [#A] History exam   :school:\n<2025-05-15>\n');
    });

    test('a title edit edits the right one of two equal sections', () {
      final markup = applied(
        '* Exam\n<2025-05-15>\n* Exam\n<2025-05-15>\n',
        (entry) => const EntryEdit(newTitle: 'Retake'),
        entry: 1,
      );

      expect(markup, '* Exam\n<2025-05-15>\n* Retake\n<2025-05-15>\n');
    });

    test('a title edit after non-ASCII text uses the right offsets', () {
      final markup = applied(
        '* 🎂 Party\n<2025-05-15>\n* Exam\n<2025-05-16>\n',
        (entry) => const EntryEdit(newTitle: 'Final'),
        entry: 1,
      );

      expect(markup, '* 🎂 Party\n<2025-05-15>\n* Final\n<2025-05-16>\n');
    });

    test('fills an empty title, keeping it apart from keyword and tags', () {
      expect(
        applied(
          '* TODO\n<2025-05-15>\n',
          (_) => const EntryEdit(newTitle: 'Exam'),
        ),
        '* TODO Exam\n<2025-05-15>\n',
      );
      expect(
        applied(
          '* :school:\n<2025-05-15>\n',
          (_) => const EntryEdit(newTitle: 'Exam'),
        ),
        '* Exam :school:\n<2025-05-15>\n',
      );
    });

    test('a new title cannot break the headline', () {
      final markup = applied(
        '* Exam\n<2025-05-15>\n',
        (_) => const EntryEdit(newTitle: ' History\nexam '),
      );

      expect(markup, '* History exam\n<2025-05-15>\n');
    });

    test('replaces title and timestamp together in the headline', () {
      final markup = applied(
        '* Exam <2025-05-15>\n',
        (entry) => EntryEdit(
          newTitle: 'History exam',
          oldTimestamp: entry.timestamps.first,
          newTimestamp: stamp('16'),
        ),
      );

      expect(markup, equals('* History exam <2025-05-16>\n'));
    });

    test('replaces title in the headline and timestamp in the body', () {
      final markup = applied(
        '* Exam <2025-05-15>\nSCHEDULED: <2025-05-15>\n',
        (entry) => EntryEdit(
          newTitle: 'History exam',
          oldTimestamp: entry.scheduled,
          newTimestamp: stamp('16'),
        ),
      );

      expect(
        markup,
        equals('* History exam <2025-05-15>\nSCHEDULED: <2025-05-16>\n'),
      );
    });

    test('keeps the old timestamp when only the headline title changes', () {
      final markup = applied(
        '* Exam <2025-05-15>\n',
        (entry) => EntryEdit(
          newTitle: 'History exam',
          oldTimestamp: entry.timestamps.first,
        ),
      );

      expect(markup, equals('* History exam <2025-05-15>\n'));
    });

    test('changes nothing when the old timestamp is not in the entry', () {
      final markup = applied(
        '* Exam\n<2025-05-15>\n',
        (_) => EntryEdit(oldTimestamp: stamp('01'), newTimestamp: stamp('16')),
      );

      expect(markup, isNull);
    });
  });
}
