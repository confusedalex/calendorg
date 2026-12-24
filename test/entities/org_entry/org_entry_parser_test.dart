import 'package:flutter_test/flutter_test.dart';

import '../../helpers/entries.dart';
import '../../helpers/org_parser_reference.dart';

void main() {
  group('entries', () {
    test('a section needs a keyword, timestamp or planning entry', () {
      const markup = '''
* Plain
just text [2025-05-05]
* TODO Undated
* Dated
<2025-05-05>
* Planned
DEADLINE: <2025-05-05>
''';

      expect(parseEntries(markup).map((e) => e.title), [
        'Undated',
        'Dated',
        'Planned',
      ]);
    });

    test('ranges point at the title and timestamps in the text', () {
      const markup = '''
* TODO Exam <2025-05-05 Mon> :school:
SCHEDULED: <2025-05-01> DEADLINE: <2025-05-04>
Notes <2025-05-06>--<2025-05-07>
''';
      final entry = parseEntries(markup).single;

      expect(entry.titleRange.of(markup), 'Exam <2025-05-05 Mon>');
      expect(entry.timestampRanges.map((r) => r.of(markup)), [
        '<2025-05-05 Mon>',
        '<2025-05-06>--<2025-05-07>',
        '<2025-05-01>',
        '<2025-05-04>',
      ]);
      expect(
        entry.unifiedTimestamps.map((t) => t.toMarkup()),
        entry.timestampRanges.map((r) => r.of(markup)),
      );
    });

    test('an invalid timestamp stays in the title and is skipped', () {
      const markup = '* Talk <2025-05-05 Mon 25:61:00> <2025-05-06>\n';
      final entry = parseEntries(markup).single;

      expect(entry.title, 'Talk <2025-05-05 Mon 25:61:00>');
      expect(entry.timestamps.map((t) => t.toMarkup()), ['<2025-05-06>']);
    });
  });

  group('compared to org_parser', () {
    const documents = {
      'mixed': '''
#+TITLE: Round trip
Text before the first heading <2026-01-01>.

* TODO Exam                                                  :school:
SCHEDULED: <2026-05-01 Fri 10:00>
:PROPERTIES:
:ID:       abc-123
:CREATED:  <2026-04-01 Wed>
:END:
:LOGBOOK:
- State "DONE"       from "TODO"       [2026-04-01 Wed 09:00]
CLOCK: [2026-04-01 Wed 09:00]--[2026-04-01 Wed 10:00] =>  1:00
:END:
Notes with *bold*, =code= and a [[https://example.org][link]].

** Sub item\t
<2026-05-02 Sat +1w>
  - list item <2026-05-03 Sun 09:00-10:00>
    continued
* Birthday 🎂
<2026-06-10 Wed>
#+BEGIN_SRC elisp
(message "<2026-06-11 Thu>")
#+END_SRC
# <2026-06-12>
: <2026-06-13>
* Rent
<2026-09-01 Tue ++1m -3d>
* Workshop
<2026-07-01 Wed>--<2026-07-03 Fri>
* Lunch <2026-10-01 Thu 12:00> with Sam >                          :social:
* DONE Report
DEADLINE: <2026-01-04 Sun -1d> SCHEDULED: <2026-01-02>
CLOSED: [2026-01-03 Sat 18:00]
''',
      'nested and ignored': '''
* Work :work:
** NEXT Slides
   SCHEDULED: <2026-01-05 Mon 09:00>
** SOMEDAY Read :books:
*** Chapter 1
    <2026-01-06>
** WAITING Feedback :review:
   DEADLINE: <2026-01-07>
* Personal :me:
** Dinner <2026-01-08 Thu 19:30>
** CANCELLED Gym
   <2026-01-09 Fri 18:00-19:00>
''',
    };

    for (final MapEntry(key: name, value: markup) in documents.entries) {
      test('finds the same entries in the $name document', () {
        const todo = ['TODO', 'NEXT', 'WAITING'];
        const done = ['DONE', 'CANCELLED'];
        const ignored = {'SOMEDAY'};

        expect(
          parseEntries(
            markup,
            keywords: [...todo, ...done],
            ignored: ignored,
          ).map(summarize).toList(),
          referenceEntries(markup, todo: todo, done: done, ignored: ignored),
        );
      });
    }

    test('planning only counts on the line after the headline', () {
      const markup = '* A\ntext\nSCHEDULED: <2026-01-01>\n';

      expect(parseEntries(markup).single.scheduled, isNull);
      expect(referenceEntries(markup).single[4], '<2026-01-01>');
    });

  });
  Map<String, List<String>> tagsByTitle(String markup, {Set<String>? ignored}) {
    final entries = parseEntries(markup, ignored: ignored ?? {});
    return {for (final entry in entries) entry.title.trim(): entry.tags};
  }

  group('parseEntriesFromDocument tag inheritance', () {
    test('a section inherits the tags of every parent section', () {
      const markup = '''
* Parent :a:b:
<2025-05-05>
** Child :c:
<2025-05-06>
*** Grandchild :d:
<2025-05-07>
** Other child
<2025-05-08>
* Second root :z:
<2025-05-09>
''';

      expect(tagsByTitle(markup), {
        'Parent': ['a', 'b'],
        'Child': ['a', 'b', 'c'],
        'Grandchild': ['a', 'b', 'c', 'd'],
        'Other child': ['a', 'b'],
        'Second root': ['z'],
      });
    });

    test('a tag repeated by a child stays in the list twice', () {
      const markup = '''
* Parent :a:
<2025-05-05>
** Child :a:
<2025-05-06>
''';

      expect(tagsByTitle(markup)['Child'], equals(['a', 'a']));
    });

    test('children of an ignored section keep their inherited tags', () {
      const markup = '''
* OTHER Parent :a:
<2025-05-05>
** Child :b:
<2025-05-06>
''';

      final tags = tagsByTitle(markup, ignored: {'OTHER'});
      expect(tags.containsKey('Parent'), isFalse);
      expect(tags['Child'], equals(['a', 'b']));
    });
  });
  group('_extractTimestamps', () {
    test('should find timestamp after range', () {
      const markup = '''
* Heading 1
<2025-05-01>--<2025-05-03>

<2025-06-01>
''';

      final entries = parseEntries(markup);

      expect(entries.first.timestamps.length, 2);
    });
  });
  group('headline sanitizing', () {
    String titleOf(String markup) =>
        parseEntries(markup, ignored: {}).single.title;

    test('removes a timestamp from the headline', () {
      expect(
        titleOf('* Meeting <2025-05-05 Mon> with Bob'),
        'Meeting with Bob',
      );
    });

    test('removes date range from headline', () {
      expect(
        titleOf('* Spain vacation <2025-05-01>--<2025-05-10>'),
        'Spain vacation',
      );
    });

    test('collapses whitespace and trims', () {
      expect(titleOf('* TODO   Call   mom  \n<2025-05-05>'), 'Call mom');
    });
  });
}
