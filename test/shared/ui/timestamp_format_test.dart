import 'package:calendorg/entities/occurrence/occurrence.dart';
import 'package:calendorg/l10n/calendorg_localizations_en.dart';
import 'package:calendorg/shared/ui/timestamp_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:org_parser/org_parser.dart';

import '../../helpers/entries.dart';

OrgTimestamp _timestamp(String markup) =>
    parseEntries('* Event\n$markup\n').single.timestamps.single;

void main() {
  final l10n = CalendorgLocalizationsEn();

  group('timesOn', () {
    test('a date without time is all day', () {
      final times = timesOn(
        _timestamp('<2025-05-05 Mon>'),
        DateTime(2025, 5, 5),
      );
      expect(times.start, isNull);
      expect(times.end, isNull);
    });

    test('a time range has start and end', () {
      final times = timesOn(
        _timestamp('<2025-05-05 Mon 09:30-09:45>'),
        DateTime(2025, 5, 5),
      );
      expect(times.start, const TimeOfDay(hour: 9, minute: 30));
      expect(times.end, const TimeOfDay(hour: 9, minute: 45));
    });

    test('a date range has its times only on the first and last day', () {
      final range = _timestamp(
        '<2025-05-01 Thu 10:00>--<2025-05-03 Sat 16:00>',
      );
      final firstDay = DateTime(2025, 5);
      expect(
        timesOn(range, firstDay).start,
        const TimeOfDay(hour: 10, minute: 0),
      );
      expect(timesOn(range, firstDay).end, isNull);
      expect(timesOn(range, DateTime(2025, 5, 2)).start, isNull);
      expect(timesOn(range, DateTime(2025, 5, 2)).end, isNull);
      expect(
        timesOn(range, DateTime(2025, 5, 3)).end,
        const TimeOfDay(hour: 16, minute: 0),
      );
    });
  });

  group('repeatLabel', () {
    test('names single steps and counts the others', () {
      expect(repeatLabel(l10n, _timestamp('<2025-05-05 Mon +1d>')), 'daily');
      expect(repeatLabel(l10n, _timestamp('<2025-05-05 Mon +1w>')), 'weekly');
      expect(
        repeatLabel(l10n, _timestamp('<2025-05-05 Mon .+2w>')),
        'every 2 weeks',
      );
      expect(
        repeatLabel(l10n, _timestamp('<2025-05-05 Mon 10:00 ++3m>')),
        'every 3 months',
      );
    });

    test('is null without a repeater', () {
      expect(repeatLabel(l10n, _timestamp('<2025-05-05 Mon>')), isNull);
      expect(repeatLabel(l10n, _timestamp('<2025-05-05 Mon -2d>')), isNull);
    });
  });

  test('compareByTimeOfDay puts all-day first and ignores repeat start', () {
    Occurrence occurrence(String markup) {
      final entry = parseEntries('* Event\n$markup\n').single;
      return Occurrence(
        entry: entry,
        date: DateTime(2025, 5, 20),
        kind: OccurrenceKind.timestamp,
        timestamp: entry.timestamps.single,
      );
    }

    final weeklyEvening = occurrence('<2025-05-06 Tue 18:00 +1w>');
    final morning = occurrence('<2025-05-20 Tue 08:00>');
    final allDay = occurrence('<2025-05-20 Tue>');

    expect([weeklyEvening, morning, allDay]..sort(compareByTimeOfDay), [
      allDay,
      morning,
      weeklyEvening,
    ]);
  });

  group('rangeDayLabel', () {
    test('counts the days of a date range', () {
      final range = _timestamp('<2025-05-01 Thu>--<2025-05-03 Sat>');
      expect(rangeDayLabel(l10n, range, DateTime(2025, 5, 2)), 'day 2 of 3');
    });

    test('is null for other timestamps', () {
      expect(
        rangeDayLabel(l10n, _timestamp('<2025-05-01>'), DateTime(2025, 5)),
        isNull,
      );
    });
  });
}
