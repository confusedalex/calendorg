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
}
