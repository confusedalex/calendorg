import '../../util.dart';
import '../habit/habit_done.dart';
import '../org_scan/org_scanner.dart';
import '../org_scan/timestamp_parser.dart';

typedef _Replacement = ({int start, int end, String text});

final _closedRegex = RegExp(r'CLOSED:\s*\[[^\]\r\n]*\]\s*');
final _indentRegex = RegExp(r'^\s*');

String changeTodoState(
  String text,
  OrgSection section,
  String? newKeyword, {
  required DateTime now,
  required List<String> todoKeywords,
  required List<String> doneKeywords,
}) {
  final oldKeyword = section.heading.keyword;
  if (oldKeyword == newKeyword) return text;

  final wasDone = doneKeywords.contains(oldKeyword);
  final isDone = doneKeywords.contains(newKeyword);

  if (isDone && !wasDone && _repeats(section, now)) {
    return markHabitDone(
      text,
      section,
      now: now,
      todoKeywords: todoKeywords,
      doneKeywords: [
        newKeyword!,
        ...doneKeywords.where((k) => k != newKeyword),
      ],
    );
  }

  final newline = text.contains('\r\n') ? '\r\n' : '\n';
  final replacements = <_Replacement>[
    _keyword(text, section, newKeyword),
    if (isDone && !wasDone) _addClosed(text, section, now, newline),
    if (wasDone && !isDone) ?_removeClosed(text, section),
  ]..sort((a, b) => b.start.compareTo(a.start));

  return replacements.fold<String>(
    text,
    (text, r) => text.replaceRange(r.start, r.end, r.text),
  );
}

bool _repeats(OrgSection section, DateTime now) =>
    [?section.scheduled, ?section.deadline, ...section.timestamps].any((found) {
      final timestamp = tryParseTimestamp(found.markup);
      return timestamp != null && shiftRepeater(timestamp, now) != null;
    });

_Replacement _keyword(String text, OrgSection section, String? newKeyword) {
  final start = section.start + section.heading.keywordStart;
  final oldKeyword = section.heading.keyword;
  if (oldKeyword == null) {
    return (start: start, end: start, text: '$newKeyword ');
  }

  var end = start + oldKeyword.length;
  if (newKeyword != null) return (start: start, end: end, text: newKeyword);

  while (end < text.length && text[end] == ' ') {
    end++;
  }
  return (start: start, end: end, text: '');
}

_Replacement _addClosed(
  String text,
  OrgSection section,
  DateTime now,
  String newline,
) {
  final closed = 'CLOSED: ${_inactive(now)}';
  final line = section.planningLine;
  if (line != null) {
    final existing = _closedRegex.firstMatch(line.text);
    if (existing != null) {
      return (
        start: line.start + existing.start,
        end: line.start + existing.end,
        text: '$closed ',
      );
    }
    final at = line.start + _indentRegex.firstMatch(line.text)!.end;
    return (start: at, end: at, text: '$closed ');
  }

  final at = _headlineEnd(text, section.start);
  return (start: at, end: at, text: '$newline$closed');
}

_Replacement? _removeClosed(String text, OrgSection section) {
  final line = section.planningLine;
  if (line == null) return null;
  final match = _closedRegex.firstMatch(line.text);
  if (match == null) return null;

  final rest = line.text.replaceRange(match.start, match.end, '');
  if (rest.trim().isNotEmpty) {
    return (
      start: line.start + match.start,
      end: line.start + match.end,
      text: '',
    );
  }

  final lineEnd = line.start + line.text.length;
  final before = text.lastIndexOf('\n', line.start - 1);
  final start = before > 0 && text[before - 1] == '\r' ? before - 1 : before;
  return (start: start, end: lineEnd, text: '');
}

int _headlineEnd(String text, int start) {
  final newline = text.indexOf('\n', start);
  if (newline == -1) return text.length;
  return newline > start && text[newline - 1] == '\r' ? newline - 1 : newline;
}

String _inactive(DateTime now) =>
    dateTimeToSimpleTimestamp(now, true, false).toMarkup();
