import 'package:calendorg/entities/habit/habit.dart';
import 'package:calendorg/entities/habit/habit_done.dart';
import 'package:calendorg/entities/org_scan/org_scanner.dart';
import 'package:calendorg/entities/org_scan/timestamp_parser.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/entries.dart';

final now = DateTime(2026, 12, 24, 10, 30);
const todo = ['TODO', 'NEXT'];
const done = ['DONE', 'CANCELLED'];

String markDone(String text, {int section = 0}) => markHabitDone(
  text,
  readText(text, [...todo, ...done])[section],
  now: now,
  todoKeywords: todo,
  doneKeywords: done,
);

String shift(String markup) =>
    shiftRepeater(parseActiveTimestamp(markup), now)!.toMarkup();

const note = '- State "DONE"       from "TODO"       [2026-12-24 Thu 10:30]';

void main() {
  group('shiftRepeater', () {
    test('+ adds the interval once', () {
      expect(shift('<2026-12-10 Thu +1w>'), '<2026-12-17 Thu +1w>');
      expect(shift('<2026-12-30 Wed +2d>'), '<2027-01-01 Fri +2d>');
    });

    test('++ adds the interval until the date is after today', () {
      expect(shift('<2026-12-10 Thu ++1w>'), '<2026-12-31 Thu ++1w>');
      expect(shift('<2026-12-20 Sun ++1d>'), '<2026-12-25 Fri ++1d>');
      expect(shift('<2026-12-30 Wed ++1d>'), '<2026-12-31 Thu ++1d>');
    });

    test('.+ adds the interval to today', () {
      expect(shift('<2026-12-01 Tue .+2d>'), '<2026-12-26 Sat .+2d>');
      expect(shift('<2027-01-05 Tue .+1d>'), '<2026-12-25 Fri .+1d>');
    });

    test('keeps the time, the habit deadline and other modifiers', () {
      expect(
        shift('<2026-12-20 Sun 7:00 .+2d/4d -1d>'),
        '<2026-12-26 Sat 07:00 .+2d/4d -1d>',
      );
      expect(
        shift('<2026-12-20 Sun 07:00-08:00 +1d>'),
        '<2026-12-21 Mon 07:00-08:00 +1d>',
      );
    });

    test('months and years overflow like Emacs', () {
      expect(shift('<2026-01-31 Sat +1m>'), '<2026-03-03 Tue +1m>');
      expect(shift('<2024-02-29 Thu +1y>'), '<2025-03-01 Sat +1y>');
    });

    test('hour repeaters work from the current time', () {
      expect(
        shift('<2026-12-24 Thu 08:00 .+2h>'),
        '<2026-12-24 Thu 12:30 .+2h>',
      );
      expect(
        shift('<2026-12-24 Thu 08:00 ++1h>'),
        '<2026-12-24 Thu 11:00 ++1h>',
      );
      expect(
        shift('<2026-12-24 Thu 08:00-09:00 +3h>'),
        '<2026-12-24 Thu 11:00-12:00 +3h>',
      );
    });

    test('leaves timestamps alone that cannot repeat', () {
      expect(
        shiftRepeater(parseActiveTimestamp('<2026-12-24 Thu>'), now),
        isNull,
      );
      expect(
        shiftRepeater(parseActiveTimestamp('<2026-12-24 Thu +0d>'), now),
        isNull,
      );
      expect(
        shiftRepeater(parseActiveTimestamp('<2026-12-24 Thu +1h>'), now),
        isNull,
      );
      expect(
        shiftRepeater(
          parseActiveTimestamp('<2026-12-24 Thu +1d>--<2026-12-25 Fri>'),
          now,
        ),
        isNull,
      );
    });
  });

  group('markHabitDone', () {
    test('reschedules, logs and records the repeat', () {
      const text = '''
* TODO Run :sport:
SCHEDULED: <2026-12-22 Tue .+2d>
:PROPERTIES:
:STYLE:    habit
:END:
:LOGBOOK:
- State "DONE"       from "TODO"       [2026-12-20 Sun 08:00]
:END:
Notes
''';

      expect(markDone(text), '''
* TODO Run :sport:
SCHEDULED: <2026-12-26 Sat .+2d>
:PROPERTIES:
:STYLE:    habit
:LAST_REPEAT: [2026-12-24 Thu 10:30]
:END:
:LOGBOOK:
$note
- State "DONE"       from "TODO"       [2026-12-20 Sun 08:00]
:END:
Notes
''');
    });

    test('creates the LOGBOOK drawer after the properties', () {
      const text =
          '* TODO Run\nSCHEDULED: <2026-12-22 Tue +1d>\n'
          ':PROPERTIES:\n:STYLE: habit\n:END:\nNotes\n';

      expect(
        markDone(text),
        '* TODO Run\nSCHEDULED: <2026-12-23 Wed +1d>\n'
        ':PROPERTIES:\n:STYLE: habit\n:LAST_REPEAT: [2026-12-24 Thu 10:30]\n'
        ':END:\n:LOGBOOK:\n$note\n:END:\nNotes\n',
      );
    });

    test('keeps the indentation of the drawers', () {
      const text =
          '* TODO Run\n  SCHEDULED: <2026-12-22 Tue +1d>\n'
          '  :PROPERTIES:\n  :STYLE: habit\n  :END:';

      expect(
        markDone(text),
        '* TODO Run\n  SCHEDULED: <2026-12-23 Wed +1d>\n'
        '  :PROPERTIES:\n  :STYLE: habit\n'
        '  :LAST_REPEAT: [2026-12-24 Thu 10:30]\n  :END:\n'
        '  :LOGBOOK:\n  $note\n  :END:',
      );
    });

    test('updates an existing LAST_REPEAT', () {
      const text =
          '* TODO Run\nSCHEDULED: <2026-12-22 Tue +1d>\n'
          ':PROPERTIES:\n:STYLE: habit\n:LAST_REPEAT: [2026-12-20 Sun 08:00]\n'
          ':END:\n:LOGBOOK:\n:END:';

      expect(
        markDone(text),
        '* TODO Run\nSCHEDULED: <2026-12-23 Wed +1d>\n'
        ':PROPERTIES:\n:STYLE: habit\n:LAST_REPEAT: [2026-12-24 Thu 10:30]\n'
        ':END:\n:LOGBOOK:\n$note\n:END:',
      );
    });

    test('finds a LOGBOOK further down and ignores an unclosed one', () {
      const later =
          '* TODO Run\nSCHEDULED: <2026-12-22 Tue +1d>\n'
          ':PROPERTIES:\n:STYLE: habit\n:END:\ntext\n:logbook:\n:END:';
      const unclosed =
          '* TODO Run\nSCHEDULED: <2026-12-22 Tue +1d>\n'
          ':PROPERTIES:\n:STYLE: habit\n:END:\n:LOGBOOK:';

      expect(markDone(later), endsWith('text\n:logbook:\n$note\n:END:'));
      expect(
        markDone(unclosed),
        endsWith(':END:\n:LOGBOOK:\n$note\n:END:\n:LOGBOOK:'),
      );
    });

    test('sets the keyword back to the first TODO keyword', () {
      const text =
          '* NEXT Run\nSCHEDULED: <2026-12-22 Tue +1d>\n'
          ':PROPERTIES:\n:STYLE: habit\n:END:';

      final result = markDone(text);

      expect(result, startsWith('* TODO Run\n'));
      expect(
        result,
        contains('- State "DONE"       from "NEXT"       [2026-12-24'),
      );
    });

    test('respects REPEAT_TO_STATE', () {
      const text =
          '* TODO Run\nSCHEDULED: <2026-12-22 Tue +1d>\n'
          ':PROPERTIES:\n:STYLE: habit\n:REPEAT_TO_STATE: NEXT\n:END:';

      expect(markDone(text), startsWith('* NEXT Run\n'));
    });

    test('a habit without a keyword stays without one', () {
      const text =
          '* Run\nSCHEDULED: <2026-12-22 Tue +1d>\n'
          ':PROPERTIES:\n:STYLE: habit\n:END:';

      final result = markDone(text);

      expect(result, startsWith('* Run\n'));
      expect(
        result,
        contains('- State "DONE"       from              [2026-12-24'),
      );
    });

    test('removes CLOSED and shifts DEADLINE', () {
      const text =
          '* TODO Run\n'
          'CLOSED: [2026-12-22 Tue 09:00] SCHEDULED: <2026-12-22 Tue +1d> '
          'DEADLINE: <2026-12-23 Wed +1d>\n'
          ':PROPERTIES:\n:STYLE: habit\n:END:';

      expect(
        markDone(text),
        startsWith(
          '* TODO Run\n'
          'SCHEDULED: <2026-12-23 Wed +1d> DEADLINE: <2026-12-24 Thu +1d>\n',
        ),
      );
    });

    test('shifts repeating timestamps in headline and body only', () {
      const text =
          '* TODO Run <2026-12-20 Sun +1w>\n'
          'SCHEDULED: <2026-12-22 Tue +1d>\n'
          ':PROPERTIES:\n:STYLE: habit\n:END:\n'
          'Also <2026-12-21 Mon ++1d> but not <2026-12-21 Mon>\n'
          '#+begin_src\n<2026-12-21 Mon +1d>\n#+end_src';

      final result = markDone(text);

      expect(result, startsWith('* TODO Run <2026-12-27 Sun +1w>\n'));
      expect(
        result,
        contains('Also <2026-12-25 Fri ++1d> but not <2026-12-21 Mon>\n'),
      );
      expect(result, contains('#+begin_src\n<2026-12-21 Mon +1d>\n'));
    });

    test('only touches its own section', () {
      const text =
          '* TODO First\nSCHEDULED: <2026-12-22 Tue +1d>\n'
          ':PROPERTIES:\n:STYLE: habit\n:END:\n'
          '* TODO Second\nSCHEDULED: <2026-12-22 Tue +1d>\n'
          ':PROPERTIES:\n:STYLE: habit\n:END:\n';

      expect(
        markDone(text, section: 1),
        startsWith(
          '* TODO First\nSCHEDULED: <2026-12-22 Tue +1d>\n'
          ':PROPERTIES:\n:STYLE: habit\n:END:\n'
          '* TODO Second\nSCHEDULED: <2026-12-23 Wed +1d>\n',
        ),
      );
    });

    test('keeps CRLF line endings', () {
      const text =
          '* TODO Run\r\nSCHEDULED: <2026-12-22 Tue +1d>\r\n'
          ':PROPERTIES:\r\n:STYLE: habit\r\n:END:\r\n';

      expect(
        markDone(text),
        '* TODO Run\r\nSCHEDULED: <2026-12-23 Wed +1d>\r\n'
        ':PROPERTIES:\r\n:STYLE: habit\r\n'
        ':LAST_REPEAT: [2026-12-24 Thu 10:30]\r\n:END:\r\n'
        ':LOGBOOK:\r\n$note\r\n:END:\r\n',
      );
    });

    test('the habit counts the new done date', () {
      const text =
          '* TODO Run\nSCHEDULED: <2026-12-24 Thu .+1d>\n'
          ':PROPERTIES:\n:STYLE: habit\n:END:\n';

      final entry = parseEntries(markDone(text)).single;
      final habit = OrgHabit.of(entry)!;

      expect(entry.habitDoneDates, [DateTime(2026, 12, 24)]);
      expect(dateOfDay(habit.scheduled), DateTime(2026, 12, 25));
      expect(
        habit.graph(now).where((d) => d.done).single.date,
        now.copyWith(hour: 0, minute: 0),
      );
    });
  });
}
