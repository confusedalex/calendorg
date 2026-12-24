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
    group('expect title', () {
      expectTitle('* TODO Call mom', 'Call mom');
      expectTitle('* TODOS list', 'TODOS list');
      expectTitle(
        '* TODO                 Call mom                ',
        'Call mom',
      );
      expectTitle('* Call mom :@phone: ', 'Call mom');
      expectTitle('* TODO', '');
      expectTitle('** ', '');
      expectTitle('* :@phone:home:family:', '');
      expectTitle('* TODO :work:', '');
      expectTitle('* TODO [#A] Call', 'Call');
      expectTitle('* [#65] Call', '[#65] Call');
    });
    test('title positions point at the title in the line', () {
      const line = '** TODO [#A]   Call mom   :work:';
      final heading = parseSection(line, todoStates)!;

      expect(line.substring(heading.titleStart, heading.titleEnd), 'Call mom');
    });
    group('expect correct tags', () {
      expectTags('* TODO Call mom :@phone:', ['@phone']);
      expectTags('* :@phone:home:family:', ['@phone', 'home', 'family']);
      expectTags('* a:b:', []);
      expectTags('* Call :work:           ', ['work']);
      expectTags('* Meeting at 10:30:', []);
      expectTags('* Call :my tag:', []);
    });
    group('expect priority', () {
      expectPriority('* TODO [#A] Call', 'A');
      expectPriority('* [#27] Call', '27');
      expectPriority('* [#65] Call', null);
      expectPriority('* Review [#A] List', null);
      expectPriority('* TODO [#a] Call', null);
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
  group('splitLines', () {
    expectLines('a\nb', [(start: 0, text: 'a'), (start: 2, text: 'b')]);
    expectLines('a\r\nb', [(start: 0, text: 'a'), (start: 3, text: 'b')]);
    expectLines('a\n', [(start: 0, text: 'a')]);
    expectLines('', []);
    expectLines('a\n\nb', [
      (start: 0, text: 'a'),
      (start: 2, text: ''),
      (start: 3, text: 'b'),
    ]);
    expectLines('\nfoo', [(start: 0, text: ''), (start: 1, text: 'foo')]);
  });
  group('readText', () {
    test('finds no sections without headlines', () {
      expect(readText('', todoStates), isEmpty);
      expect(readText('just text\nmore text', todoStates), isEmpty);
    });

    test('ignores text before the first headline', () {
      const text = 'intro\n* A\nbody\n* B';
      final sections = readText(text, todoStates);

      expect(sections.map((s) => s.heading.title), ['A', 'B']);
      expect(sections.first.lines, [(start: 10, text: 'body')]);
      expect(sections.last.lines, isEmpty);
    });

    test('start and end cover each section', () {
      const text = 'intro\n* A\nbody\n* B';
      final sections = readText(text, todoStates);

      expect(sections.first.start, 6);
      expect(sections.first.end, 15);
      expect(sections.last.end, text.length);
      expect(sections.map((s) => text.substring(s.start, s.end)), [
        '* A\nbody\n',
        '* B',
      ]);
    });

    test('keeps sub-headings as their own sections', () {
      final sections = readText('* A\n** B\n* C', todoStates);

      expect(sections.map((s) => s.heading.level), [1, 2, 1]);
    });

    test('a headline at the end has no body lines', () {
      final sections = readText('* A\n', todoStates);

      expect(sections.single.lines, isEmpty);
      expect(sections.single.end, 4);
    });
  });
  group('timestamps', () {
    expectTimestamps('* Meeting <2026-10-08 Thu 10:00>', [
      (start: 10, markup: '<2026-10-08 Thu 10:00>'),
    ]);
    expectTimestamps('* A\n<2026-10-08>', [(start: 4, markup: '<2026-10-08>')]);
    expectTimestamps('* A\n<2026-10-08>--<2026-10-10>', [
      (start: 4, markup: '<2026-10-08>--<2026-10-10>'),
    ]);
    expectTimestamps('* A\nsee <2026-01-01> and <2026-02-02>', [
      (start: 8, markup: '<2026-01-01>'),
      (start: 25, markup: '<2026-02-02>'),
    ]);
    expectTimestamps('* TODO [#A] Talk <2026-10-08 Thu> :work:\n<2026-10-09>', [
      (start: 17, markup: '<2026-10-08 Thu>'),
      (start: 41, markup: '<2026-10-09>'),
    ]);
    expectTimestamps('* A\n<2026-10-08>-<2026-10-10>', [
      (start: 4, markup: '<2026-10-08>-<2026-10-10>'),
    ]);
    expectTimestamps('* A\n[2026-10-08]', []);
    expectTimestamps('* A\na < b > c', []);
    expectTimestamps('* A\n<<target>>', []);
    expectTimestamps('* Call :work:', []);
    expectTimestamps('* A <2026-10-08>\n* B\n<2026-10-09>', [
      (start: 4, markup: '<2026-10-08>'),
    ]);
  });
  group('ignored lines', () {
    expectTimestamps('* A\n# <2026-10-01>\n#\n#+CAPTION: <2026-10-02>', []);
    expectTimestamps('* A\n: <2026-10-03>\n  : <2026-10-04>', []);
    expectTimestamps('* A\n#hashtag <2026-10-05>', [
      (start: 13, markup: '<2026-10-05>'),
    ]);
    expectTimestamps('* A\n:not fixed width <2026-10-06>', [
      (start: 21, markup: '<2026-10-06>'),
    ]);
  });
  group('drawers and blocks', () {
    expectTimestamps(
      '* A\n:PROPERTIES:\n:CREATED: <2026-10-01>\n:END:\n<2026-10-02>',
      [(start: 46, markup: '<2026-10-02>')],
    );
    expectTimestamps(
      '* A\n  :LOGBOOK:\n  - Note <2026-10-01>\n  :end:\n<2026-10-02>',
      [(start: 46, markup: '<2026-10-02>')],
    );
    expectTimestamps(
      '* A\n#+begin_src org\n<2026-10-01>\n#+end_src\n<2026-10-02>',
      [(start: 43, markup: '<2026-10-02>')],
    );
    expectTimestamps('* A\n#+BEGIN_EXAMPLE\n<2026-10-01>\n#+END_EXAMPLE', []);
    expectTimestamps('* A\n#+begin_comment\n<2026-10-01>\n#+end_comment', []);
    expectTimestamps('* A\n#+begin_quote\n<2026-10-01>\n#+end_quote', [
      (start: 18, markup: '<2026-10-01>'),
    ]);
    expectTimestamps('* A\n:LOGBOOK:\n<2026-10-01>', [
      (start: 14, markup: '<2026-10-01>'),
    ]);
    expectTimestamps('* A\n#+begin_src\n<2026-10-01>\n# <2026-10-02>', [
      (start: 16, markup: '<2026-10-01>'),
    ]);
    expectTimestamps(
      '* A\n:END:\n<2026-10-01>\n:LOGBOOK:\n<2026-10-02>\n:END:',
      [(start: 10, markup: '<2026-10-01>')],
    );
    expectTimestamps('* A\n#+begin_src\n* B <2026-10-01>\n#+end_src', []);
    test('a headline ends an open block', () {
      final sections = readText(
        '* A\n#+begin_src\n* B <2026-10-01>\n<2026-10-02>\n#+end_src',
        todoStates,
      );

      expect(sections.last.timestamps.map((t) => t.markup), [
        '<2026-10-01>',
        '<2026-10-02>',
      ]);
    });
  });
  group('properties', () {
    test('reads the property drawer after the headline', () {
      const text =
          '* A\n:PROPERTIES:\n:STYLE:    habit\n:Last_Repeat: [2026-01-01]\n'
          ':EMPTY:\n:END:';
      final section = readText(text, todoStates).single;

      expect(section.property('style'), 'habit');
      expect(section.property('LAST_REPEAT'), '[2026-01-01]');
      expect(section.property('EMPTY'), '');
      expect(section.properties!.start.text, ':PROPERTIES:');
      expect(section.properties!.end.text, ':END:');
      expect(section.properties!.lines['STYLE']!.start, 17);
    });

    test('reads the property drawer after the planning line', () {
      const text =
          '* A\nSCHEDULED: <2026-01-01 Thu .+1d>\n'
          '  :PROPERTIES:\n  :STYLE: habit\n  :END:';
      final section = readText(text, todoStates).single;

      expect(section.planningLine!.text, 'SCHEDULED: <2026-01-01 Thu .+1d>');
      expect(section.property('STYLE'), 'habit');
    });

    test('ignores a property drawer further down', () {
      const text = '* A\ntext\n:PROPERTIES:\n:STYLE: habit\n:END:';

      expect(readText(text, todoStates).single.properties, isNull);
    });

    test('ignores an unclosed property drawer', () {
      const text = '* A\n:PROPERTIES:\n:STYLE: habit';

      expect(readText(text, todoStates).single.properties, isNull);
    });

    test('accepts an appending property', () {
      const text = '* A\n:PROPERTIES:\n:STYLE+: habit\n:END:';

      expect(readText(text, todoStates).single.property('STYLE'), 'habit');
    });

    test('knows where the keyword starts', () {
      expect(parseSection('** TODO Call', todoStates)!.keywordStart, 3);
      expect(parseSection('*   Call', todoStates)!.keywordStart, 4);
    });
  });
  group('planning', () {
    expectPlanning(
      '* A\nSCHEDULED: <2026-10-08>',
      scheduled: (start: 15, markup: '<2026-10-08>'),
    );
    expectPlanning(
      '* A\nDEADLINE: <2026-10-09>',
      deadline: (start: 14, markup: '<2026-10-09>'),
    );
    expectPlanning(
      '* A\nSCHEDULED: <2026-10-08> DEADLINE: <2026-10-09>',
      scheduled: (start: 15, markup: '<2026-10-08>'),
      deadline: (start: 38, markup: '<2026-10-09>'),
    );
    expectPlanning(
      '* A\n  DEADLINE: <2026-10-09>   SCHEDULED: <2026-10-08>',
      scheduled: (start: 42, markup: '<2026-10-08>'),
      deadline: (start: 16, markup: '<2026-10-09>'),
    );
    expectPlanning(
      '* A\nCLOSED: [2026-10-07] SCHEDULED: <2026-10-08>',
      scheduled: (start: 36, markup: '<2026-10-08>'),
    );
    expectPlanning(
      '* A\nSCHEDULED: <2026-10-08>\n<2026-10-10>',
      scheduled: (start: 15, markup: '<2026-10-08>'),
      timestamps: [(start: 28, markup: '<2026-10-10>')],
    );
    expectPlanning(
      '* A\ntext\nSCHEDULED: <2026-10-08>',
      timestamps: [(start: 20, markup: '<2026-10-08>')],
    );
    expectPlanning(
      '* A\n\nSCHEDULED: <2026-10-08>',
      timestamps: [(start: 16, markup: '<2026-10-08>')],
    );
    expectPlanning('* A\nCLOSED: [2026-10-08]');
    expectPlanning(
      '* A\n<2026-10-08>',
      timestamps: [(start: 4, markup: '<2026-10-08>')],
    );
    expectPlanning(
      '* A\nSCHEDULED: <2026-10-08>\n* B\nDEADLINE: <2026-10-09>',
      scheduled: (start: 15, markup: '<2026-10-08>'),
    );
  });
}

void expectPlanning(
  String text, {
  FoundTimestamp? scheduled,
  FoundTimestamp? deadline,
  List<FoundTimestamp> timestamps = const [],
}) {
  test('should find planning in ${text.replaceAll('\n', r'\n')}', () {
    final section = readText(text, todoStates).first;

    expect(section.scheduled, scheduled);
    expect(section.deadline, deadline);
    expect(section.timestamps, timestamps);
    for (final timestamp in [?section.scheduled, ?section.deadline]) {
      expect(
        text.substring(
          timestamp.start,
          timestamp.start + timestamp.markup.length,
        ),
        timestamp.markup,
      );
    }
  });
}

void expectTimestamps(String text, List<FoundTimestamp> timestamps) {
  test('should find timestamps in ${text.replaceAll('\n', r'\n')}', () {
    final found = readText(text, todoStates).first.timestamps;

    expect(found, equals(timestamps));
    for (final timestamp in found) {
      expect(
        text.substring(
          timestamp.start,
          timestamp.start + timestamp.markup.length,
        ),
        timestamp.markup,
      );
    }
  });
}

void expectLines(String text, List<Line> lines) {
  test(
    'should split ${text.replaceAll('\r', r'\r').replaceAll('\n', r'\n')}',
    () {
      expect(splitLines(text), equals(lines));
    },
  );
}

void invalidHeadline(String markup) {
  test('should return null for $markup', () {
    expect(parseSection(markup, todoStates), isNull);
  });
}

void expectTitle(String line, String title) {
  test('should return correct title for $line', () {
    expect(parseSection(line, todoStates)?.title, equals(title));
  });
}

void expectTags(String line, List<String> tags) {
  test('should return correct tags for $line', () {
    expect(parseSection(line, todoStates)?.tags, equals(tags));
  });
}

void expectPriority(String line, String? priority) {
  test('should return correct priority for $line', () {
    expect(parseSection(line, todoStates)?.priority, equals(priority));
  });
}
