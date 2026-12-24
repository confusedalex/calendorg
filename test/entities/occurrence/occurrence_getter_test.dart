import 'package:calendorg/entities/occurrence/occurrence.dart';
import 'package:calendorg/entities/occurrence/occurrence_getter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/entries.dart';

String habit(String title, String scheduled) =>
    '* TODO $title\nSCHEDULED: <$scheduled>\n'
    ':PROPERTIES:\n:STYLE: habit\n:END:\n';

void main() {
  final today = DateTime(2026, 12, 24, 15);
  final entries = parseEntries(
    '${habit('Overdue', '2026-12-20 Sun .+1d')}'
    '${habit('Due', '2026-12-24 Thu .+1d')}'
    '${habit('Later', '2026-12-26 Sat .+2d')}'
    '${habit('Broken', '2026-12-24 Thu')}'
    '* TODO Dentist\nSCHEDULED: <2026-12-24 Thu>\n'
    '* Gym\n<2026-12-21 Mon +1d>\n',
  );

  group('occurrencesInRange', () {
    test('leaves habits out', () {
      final occurrences = occurrencesInRange(
        entries,
        DateTimeRange(start: DateTime(2026, 12, 1), end: DateTime(2027, 1, 31)),
      );

      expect(occurrences.map((o) => o.entry.title).toSet(), {
        'Broken',
        'Dentist',
        'Gym',
      });
    });
  });

  group('dueHabitsOn', () {
    test('gives due and overdue habits one occurrence today', () {
      final occurrences = dueHabitsOn(entries, today);

      expect(occurrences.map((o) => o.entry.title), ['Overdue', 'Due']);
      expect(occurrences.map((o) => o.date).toSet(), {DateTime(2026, 12, 24)});
      expect(occurrences.first.kind, OccurrenceKind.scheduled);
      expect(
        occurrences.first.timestamp,
        same(occurrences.first.entry.scheduled),
      );
    });
  });

  group('overdueOn', () {
    final day = DateTime(2025, 5, 10);
    const done = ['DONE'];

    test('carries a past SCHEDULED and DEADLINE of an open task over', () {
      final entries = parseEntries(
        '* TODO Write report\n'
        'SCHEDULED: <2025-05-08 Thu> DEADLINE: <2025-05-07 Wed>\n',
      );

      final overdue = overdueOn(entries, day, doneKeywords: done);

      expect(overdue.map((o) => (o.kind, o.dayOffset, o.date)), [
        (OccurrenceKind.scheduled, 2, day),
        (OccurrenceKind.deadline, 3, day),
      ]);
    });

    test('skips done tasks, future dates and today', () {
      final entries = parseEntries(
        '* DONE Finished\nSCHEDULED: <2025-05-01 Thu>\n'
        '* TODO Today\nSCHEDULED: <2025-05-10 Sat>\n'
        '* TODO Later\nDEADLINE: <2025-05-12 Mon>\n',
      );

      expect(overdueOn(entries, day, doneKeywords: done), isEmpty);
    });

    test('leaves habits to the habit logic', () {
      final entries = parseEntries(habit('Run', '2025-05-01 Thu .+1d'));

      expect(overdueOn(entries, day, doneKeywords: done), isEmpty);
    });
  });

  group('deadlineWarningsOn', () {
    final day = DateTime(2025, 5, 10);
    const done = ['DONE'];
    List<int> offsets(String markup, int warningDays) => deadlineWarningsOn(
      parseEntries(markup),
      day,
      doneKeywords: done,
      warningDays: warningDays,
    ).map((o) => o.dayOffset).toList();

    test('warns about deadlines inside the window', () {
      const markup =
          '* TODO Soon\nDEADLINE: <2025-05-14 Wed>\n'
          '* TODO Far\nDEADLINE: <2025-06-20 Fri>\n'
          '* TODO Today\nDEADLINE: <2025-05-10 Sat>\n'
          '* DONE Done\nDEADLINE: <2025-05-12 Mon>\n';

      expect(offsets(markup, 14), [-4]);
      expect(offsets(markup, 3), isEmpty);
    });

    test('is off with zero days', () {
      expect(offsets('* TODO Soon\nDEADLINE: <2025-05-11 Sun>\n', 0), isEmpty);
    });

    test('a delay on the timestamp wins over the setting', () {
      const markup =
          '* TODO Short\nDEADLINE: <2025-05-14 Wed -2d>\n'
          '* TODO Long\nDEADLINE: <2025-05-30 Fri -3w>\n';

      expect(offsets(markup, 7), [-20]);
      expect(offsets(markup, 0), [-20]);
    });
  });

  group('agendaOccurrences', () {
    test('shows an overdue repeating task once under today', () {
      final entries = parseEntries(
        '* TODO Water plants\nSCHEDULED: <2025-05-08 Thu +1d>\n',
      );

      final onToday = agendaOccurrences(
        entries,
        DateTime(2025, 5, 10, 15),
        days: 3,
        doneKeywords: const ['DONE'],
      ).where((o) => o.date == DateTime(2025, 5, 10));

      expect(onToday.map((o) => o.dayOffset), [2]);
    });
  });
}
