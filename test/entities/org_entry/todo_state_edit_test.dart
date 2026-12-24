import 'package:calendorg/entities/org_entry/todo_state_edit.dart';
import 'package:calendorg/entities/org_scan/org_scanner.dart';
import 'package:flutter_test/flutter_test.dart';

final now = DateTime(2026, 12, 24, 10, 30);
const todo = ['TODO', 'NEXT'];
const done = ['DONE', 'CANCELLED'];
const closed = 'CLOSED: [2026-12-24 Thu 10:30]';

String change(String text, String? keyword, {int section = 0}) =>
    changeTodoState(
      text,
      readText(text, [...todo, ...done])[section],
      keyword,
      now: now,
      todoKeywords: todo,
      doneKeywords: done,
    );

void main() {
  group('changeTodoState', () {
    test('marks a task done and closes it', () {
      expect(
        change('* TODO Call mom\nSome text\n', 'DONE'),
        '* DONE Call mom\n$closed\nSome text\n',
      );
    });

    test('puts CLOSED in front of an existing planning line', () {
      expect(
        change(
          '* TODO [#A] Pay rent :home:\n  DEADLINE: <2026-12-30 Wed>\n',
          'DONE',
        ),
        '* DONE [#A] Pay rent :home:\n  $closed DEADLINE: <2026-12-30 Wed>\n',
      );
    });

    test('reopening removes CLOSED and keeps the rest of the line', () {
      expect(
        change(
          '* DONE Pay rent\n$closed DEADLINE: <2026-12-30 Wed>\nBody\n',
          'TODO',
        ),
        '* TODO Pay rent\nDEADLINE: <2026-12-30 Wed>\nBody\n',
      );
    });

    test('reopening removes a planning line that only had CLOSED', () {
      expect(
        change('* DONE Call mom\n$closed\nBody\n', 'NEXT'),
        '* NEXT Call mom\nBody\n',
      );
    });

    test('switching between open states touches only the keyword', () {
      expect(
        change('* TODO Read\nSCHEDULED: <2026-12-24 Thu>\n', 'NEXT'),
        '* NEXT Read\nSCHEDULED: <2026-12-24 Thu>\n',
      );
    });

    test('adds and removes the keyword', () {
      expect(change('* Read a book\n', 'TODO'), '* TODO Read a book\n');
      expect(change('* TODO  Read a book\n', null), '* Read a book\n');
    });

    test('changes the right section', () {
      expect(
        change('* TODO One\n* TODO Two\n', 'DONE', section: 1),
        '* TODO One\n* DONE Two\n$closed\n',
      );
    });

    test('keeps CRLF line endings', () {
      expect(
        change('* TODO Call\r\nBody\r\n', 'DONE'),
        '* DONE Call\r\n$closed\r\nBody\r\n',
      );
    });

    test('a repeating task moves on instead of staying done', () {
      final result = change(
        '* TODO Water plants\nSCHEDULED: <2026-12-20 Sun +1w>\n',
        'DONE',
      );

      expect(result, startsWith('* TODO Water plants\n'));
      expect(result, contains('SCHEDULED: <2026-12-27 Sun +1w>'));
      expect(result, contains('- State "DONE"       from "TODO"'));
      expect(result, isNot(contains('CLOSED')));
    });

    test('a repeating task logs the chosen done state', () {
      final result = change(
        '* TODO Water plants\nSCHEDULED: <2026-12-20 Sun +1w>\n',
        'CANCELLED',
      );

      expect(result, contains('- State "CANCELLED"  from "TODO"'));
    });

    test('nothing changes for the same keyword', () {
      const text = '* TODO Read\n';
      expect(change(text, 'TODO'), text);
    });
  });
}
