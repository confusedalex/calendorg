import 'package:calendorg/entities/habit/habit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/entries.dart';

final today = DateTime(2026, 12, 24);

OrgHabit? habitOf(String markup) => OrgHabit.of(parseEntries(markup).single);

String habitMarkup(String scheduled, [List<String> doneDays = const []]) => [
  '* TODO Habit',
  'SCHEDULED: <$scheduled>',
  ':PROPERTIES:',
  ':STYLE:    habit',
  ':END:',
  ':LOGBOOK:',
  for (final day in doneDays.reversed)
    '- State "DONE"       from "TODO"       [$day 08:00]',
  ':END:',
].join('\n');

List<String> repeat(int count, String day) => List.filled(count, day);

void main() {
  group('habitDoneDates', () {
    test('reads DONE state changes and closing notes', () {
      final dates = habitDoneDates(
        [
          '- State "DONE"       from "TODO"       [2026-12-22 Tue 08:00]',
          '  - State "DONE"       from "NEXT"       [2026-12-20 Sun]',
          '- CLOSING NOTE [2026-12-18 Fri 09:00]',
          '- State "WAIT"       from "TODO"       [2026-12-17 Thu]',
          '- Note taken on [2026-12-16 Wed]',
          'State "DONE" from "TODO" [2026-12-15 Tue]',
        ],
        ['DONE'],
      );

      expect(dates, [
        DateTime(2026, 12, 22),
        DateTime(2026, 12, 20),
        DateTime(2026, 12, 18),
      ]);
    });

    test('uses every done keyword', () {
      final dates = habitDoneDates(
        [
          '- State "CANCELLED"  from "TODO"       [2026-12-22 Tue]',
          '- State "DONE"       from "TODO"       [2026-12-21 Mon]',
        ],
        ['DONE', 'CANCELLED'],
      );

      expect(dates, hasLength(2));
    });

    test('takes the last timestamp on the line', () {
      final dates = habitDoneDates(
        ['- State "DONE"       from "TODO"  [2026-01-01] [2026-12-22 Tue]'],
        ['DONE'],
      );

      expect(dates, [DateTime(2026, 12, 22)]);
    });

    test('stops after 28 dates', () {
      final lines = [
        for (var day = 1; day <= 31; day++)
          '- State "DONE" from "TODO" '
              '[2026-12-${day.toString().padLeft(2, '0')}]',
      ];

      expect(habitDoneDates(lines, ['DONE']), hasLength(28));
    });
  });

  group('OrgHabit.of', () {
    test('needs the habit style', () {
      expect(habitOf('* TODO A\nSCHEDULED: <2026-12-24 Thu .+1d>'), isNull);
    });

    test('needs a scheduled repeater in days, weeks, months or years', () {
      expect(habitOf(habitMarkup('2026-12-24 Thu')), isNull);
      expect(habitOf(habitMarkup('2026-12-24 Thu 10:00 +2h')), isNull);
      expect(habitOf(habitMarkup('2026-12-24 Thu +0d')), isNull);
      expect(habitOf(habitMarkup('2026-12-24 Thu .+1d')), isNotNull);
    });

    test('needs a deadline repeat longer than the scheduled repeat', () {
      expect(habitOf(habitMarkup('2026-12-24 Thu .+2d/2d')), isNull);
      expect(habitOf(habitMarkup('2026-12-24 Thu .+2d/1d')), isNull);
    });

    test('converts repeats to days like Emacs', () {
      expect(habitOf(habitMarkup('2026-12-24 Thu +1w'))!.scheduledRepeat, 7);
      expect(habitOf(habitMarkup('2026-12-24 Thu +1m'))!.scheduledRepeat, 30);
      expect(habitOf(habitMarkup('2026-12-24 Thu +3m'))!.scheduledRepeat, 91);
      expect(habitOf(habitMarkup('2026-12-24 Thu +1y'))!.scheduledRepeat, 365);
    });

    test('computes the deadline from the deadline repeat', () {
      final habit = habitOf(habitMarkup('2026-12-26 Sat .+2d/4d'))!;

      expect(dateOfDay(habit.scheduled), DateTime(2026, 12, 26));
      expect(dateOfDay(habit.deadline), DateTime(2026, 12, 28));
      expect(habit.repeatType, '.+');
    });

    test('without a deadline repeat the deadline is the scheduled day', () {
      final habit = habitOf(habitMarkup('2026-12-26 Sat ++1d'))!;

      expect(habit.deadline, habit.scheduled);
    });
  });

  group('graph', () {
    test('covers 21 days before today and 6 after', () {
      final graph = habitOf(habitMarkup('2026-12-24 Thu .+1d'))!.graph(today);

      expect(graph, hasLength(28));
      expect(graph.first.date, DateTime(2026, 12, 3));
      expect(graph.last.date, DateTime(2026, 12, 30));
      expect(graph.where((day) => day.today).single.date, today);
    });

    test('a new habit scheduled for today', () {
      final graph = habitOf(habitMarkup('2026-12-24 Thu .+1d'))!.graph(today);

      expect(graph.map((d) => '$d'), [
        ...repeat(21, 'clear-light'),
        'alert!',
        ...repeat(6, 'overdue-light'),
      ]);
    });

    test('a .+ habit with a deadline repeat', () {
      final habit = habitOf(
        habitMarkup('2026-12-26 Sat .+2d/4d', ['2026-12-18', '2026-12-22']),
      )!;

      expect(habit.graph(today).map((d) => '$d'), [
        ...repeat(15, 'clear-light'),
        'ready*',
        'clear-light',
        'ready-light',
        'ready-light',
        'ready*',
        'clear-light',
        'clear!',
        'clear-light',
        'ready-light',
        'ready-light',
        'alert-light',
        'overdue-light',
        'overdue-light',
      ]);
    });

    test('a + habit replays the scheduled days', () {
      final habit = habitOf(
        habitMarkup('2026-12-31 Thu +1w', [
          '2026-12-10',
          '2026-12-17',
          '2026-12-24',
        ]),
      )!;

      expect(habit.graph(today).map((d) => '$d'), [
        ...repeat(7, 'clear-light'),
        'ready*',
        ...repeat(6, 'clear-light'),
        'ready*',
        ...repeat(6, 'clear-light'),
        'clear*',
        ...repeat(6, 'clear-light'),
      ]);
    });

    test('a ++ habit replays the done history', () {
      final habit = habitOf(
        habitMarkup('2026-12-25 Fri ++1d', [
          '2026-12-20',
          '2026-12-22',
          '2026-12-23',
        ]),
      )!;

      expect(habit.graph(today).map((d) => '$d'), [
        ...repeat(17, 'clear-light'),
        'ready*',
        'alert-light',
        'overdue*',
        'ready*',
        'clear!',
        'alert-light',
        ...repeat(5, 'overdue-light'),
      ]);
    });

    test('missed days in the past stay red', () {
      final habit = habitOf(
        habitMarkup('2026-12-20 Sun .+1d', ['2026-12-15']),
      )!;

      expect(habit.graph(today).map((d) => '$d'), [
        ...repeat(12, 'clear-light'),
        'clear*',
        ...repeat(4, 'clear-light'),
        'alert-light',
        ...repeat(3, 'overdue'),
        'overdue!',
        ...repeat(6, 'overdue-light'),
      ]);
    });
  });

  group('urgency', () {
    test('grows the further the habit is behind', () {
      final upcoming = habitOf(
        habitMarkup('2026-12-26 Sat .+2d/4d', ['2026-12-22']),
      )!;
      final overdue = habitOf(
        habitMarkup('2026-12-20 Sun .+1d', ['2026-12-15']),
      )!;

      expect(upcoming.urgency(today), 950);
      expect(overdue.urgency(today), 1540);
    });

    test('adds 50 on the deadline day', () {
      final habit = habitOf(habitMarkup('2026-12-22 Tue .+2d/4d'))!;

      expect(habit.urgency(today), 1000 + 20 + 50 + 100);
    });
  });

  test('the parser only collects done dates for habits', () {
    final entries = parseEntries(
      '${habitMarkup('2026-12-24 Thu .+1d', ['2026-12-20'])}\n'
      '* TODO Not a habit\nSCHEDULED: <2026-12-24 Thu .+1d>\n'
      ':LOGBOOK:\n- State "DONE" from "TODO" [2026-12-20]\n:END:',
    );

    expect(entries.first.habitDoneDates, [DateTime(2026, 12, 20)]);
    expect(entries.last.habitDoneDates, isNull);
  });
}
