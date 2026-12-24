import 'package:collection/collection.dart';
import 'package:org_parser/org_parser.dart' hide OrgSection;

import '../../util.dart';
import '../org_scan/org_scanner.dart';
import '../org_scan/timestamp_parser.dart';
import 'habit.dart';

typedef _Replacement = ({int start, int end, String text});

final _closedRegex = RegExp(r'CLOSED:\s*\[[^\]\r\n]*\]\s*');
final _logbookStartRegex = RegExp(r'^\s*:LOGBOOK:\s*$', caseSensitive: false);
final _drawerEndRegex = RegExp(r'^\s*:END:\s*$', caseSensitive: false);
final _indentRegex = RegExp(r'^\s*');

String markHabitDone(
  String text,
  OrgSection section, {
  required DateTime now,
  required List<String> todoKeywords,
  required List<String> doneKeywords,
}) {
  final newline = text.contains('\r\n') ? '\r\n' : '\n';
  final replacements = <_Replacement>[
    ?_resetKeyword(section, todoKeywords, doneKeywords),
    ?_planningLine(section, now),
    for (final found in section.timestamps) ?_shiftedTimestamp(found, now),
    ?_lastRepeat(section, now, newline),
    _logNote(text, section, now, doneKeywords, newline),
  ]..sort((a, b) => b.start.compareTo(a.start));

  return replacements.fold<String>(
    text,
    (text, r) => text.replaceRange(r.start, r.end, r.text),
  );
}

_Replacement? _resetKeyword(
  OrgSection section,
  List<String> todoKeywords,
  List<String> doneKeywords,
) {
  final keyword = section.heading.keyword;
  if (keyword == null) return null;

  final repeatTo = section.property('REPEAT_TO_STATE');
  final newKeyword =
      repeatTo != null &&
          (todoKeywords.contains(repeatTo) || doneKeywords.contains(repeatTo))
      ? repeatTo
      : todoKeywords.firstOrNull ?? keyword;
  if (newKeyword == keyword) return null;

  final start = section.start + section.heading.keywordStart;
  return (start: start, end: start + keyword.length, text: newKeyword);
}

_Replacement? _planningLine(OrgSection section, DateTime now) {
  final line = section.planningLine;
  if (line == null) return null;

  final changes = <_Replacement>[
    for (final found in [?section.scheduled, ?section.deadline])
      ?_shiftedTimestamp((
        start: found.start - line.start,
        markup: found.markup,
      ), now),
    for (final closed in _closedRegex.allMatches(line.text))
      (start: closed.start, end: closed.end, text: ''),
  ]..sort((a, b) => b.start.compareTo(a.start));
  if (changes.isEmpty) return null;

  final newText = changes
      .fold<String>(
        line.text,
        (text, r) => text.replaceRange(r.start, r.end, r.text),
      )
      .trimRight();
  return (start: line.start, end: line.start + line.text.length, text: newText);
}

_Replacement? _shiftedTimestamp(FoundTimestamp found, DateTime now) {
  final timestamp = tryParseTimestamp(found.markup);
  if (timestamp == null) return null;
  final shifted = shiftRepeater(timestamp, now);
  if (shifted == null) return null;
  return (
    start: found.start,
    end: found.start + found.markup.length,
    text: shifted.toMarkup(),
  );
}

OrgTimestamp? shiftRepeater(OrgTimestamp timestamp, DateTime now) {
  final (date, time, modifiers) = switch (timestamp) {
    OrgSimpleTimestamp(:final date, :final time, :final modifiers) => (
      date,
      time,
      modifiers,
    ),
    OrgTimeRangeTimestamp(:final date, :final timeStart, :final modifiers) => (
      date,
      timeStart,
      modifiers,
    ),
    OrgDateRangeTimestamp() => (null, null, const <OrgTimestampModifier>[]),
  };
  final repeater = modifiers.firstWhereOrNull((m) => m.isRepeater);
  if (date == null || repeater == null) return null;

  var count = int.parse(repeater.value);
  var unit = repeater.unit;
  if (count == 0) return null;
  if (unit == 'w') {
    count *= 7;
    unit = 'd';
  }
  if (unit == 'h' && time == null) return null;

  DateTime add(DateTime t, int n) => switch (unit) {
    'h' => t.add(Duration(hours: n)),
    'm' => DateTime(t.year, t.month + n, t.day, t.hour, t.minute),
    'y' => DateTime(t.year + n, t.month, t.day, t.hour, t.minute),
    _ => DateTime(t.year, t.month, t.day + n, t.hour, t.minute),
  };

  final old = DateTime(
    int.parse(date.year),
    int.parse(date.month),
    int.parse(date.day),
    int.parse(time?.hour ?? '0'),
    int.parse(time?.minute ?? '0'),
  );
  var start = old;
  switch (repeater.prefix) {
    case '.+':
      start = add(
        unit == 'h'
            ? DateTime(now.year, now.month, now.day, now.hour, now.minute)
            : DateTime(now.year, now.month, now.day, old.hour, old.minute),
        count,
      );
    case '++':
      do {
        start = add(start, count);
      } while (unit == 'h'
          ? !now.isBefore(start)
          : dayNumber(now) >= dayNumber(start));
    default:
      start = add(start, count);
  }

  final newDate = dateTimeToOrgDate(start);
  return switch (timestamp) {
    OrgSimpleTimestamp(:final prefix, :final suffix) => OrgSimpleTimestamp(
      prefix,
      newDate,
      time == null ? null : dateTimeToOrgTime(start),
      modifiers,
      suffix,
    ),
    OrgTimeRangeTimestamp(:final prefix, :final timeEnd, :final suffix) =>
      OrgTimeRangeTimestamp(
        prefix,
        newDate,
        dateTimeToOrgTime(start),
        unit == 'h'
            ? dateTimeToOrgTime(
                DateTime(
                  old.year,
                  old.month,
                  old.day,
                  int.parse(timeEnd.hour),
                  int.parse(timeEnd.minute),
                ).add(start.difference(old)),
              )
            : timeEnd,
        modifiers,
        suffix,
      ),
    OrgDateRangeTimestamp() => null,
  };
}

_Replacement? _lastRepeat(OrgSection section, DateTime now, String newline) {
  final drawer = section.properties;
  if (drawer == null) return null;

  final indent = _indentOf(drawer.start.text);
  final property = '$indent:LAST_REPEAT: ${_inactiveTimestamp(now)}';
  final existing = drawer.lines['LAST_REPEAT'];
  if (existing != null) {
    return (
      start: existing.start,
      end: existing.start + existing.text.length,
      text: property,
    );
  }

  final endIndex = section.lines.indexWhere((l) => l.start == drawer.end.start);
  final before = section.lines[endIndex - 1];
  final at = before.start + before.text.length;
  return (start: at, end: at, text: '$newline$property');
}

_Replacement _logNote(
  String text,
  OrgSection section,
  DateTime now,
  List<String> doneKeywords,
  String newline,
) {
  final doneWord = doneKeywords.firstOrNull ?? 'DONE';
  final from = section.heading.keyword;
  final note =
      '- State ${'"$doneWord"'.padRight(12)} from '
      '${(from == null ? '' : '"$from"').padRight(12)} '
      '${_inactiveTimestamp(now)}';

  final logbook = _findLogbook(section);
  if (logbook != null) {
    final at = logbook.start + logbook.text.length;
    return (
      start: at,
      end: at,
      text: '$newline${_indentOf(logbook.text)}$note',
    );
  }

  final anchor = section.properties?.end ?? section.planningLine;
  final indent = anchor == section.properties?.end && anchor != null
      ? _indentOf(anchor.text)
      : '';
  final at = anchor == null
      ? _headlineEnd(text, section.start)
      : anchor.start + anchor.text.length;
  return (
    start: at,
    end: at,
    text: '$newline$indent:LOGBOOK:$newline$indent$note$newline$indent:END:',
  );
}

Line? _findLogbook(OrgSection section) {
  final metadataEnd = section.properties?.end ?? section.planningLine;
  final lines = section.lines;
  final from = metadataEnd == null
      ? 0
      : lines.indexWhere((l) => l.start == metadataEnd.start) + 1;

  for (var i = from; i < lines.length; i++) {
    if (!_logbookStartRegex.hasMatch(lines[i].text)) continue;
    final closed = lines
        .skip(i + 1)
        .any((l) => _drawerEndRegex.hasMatch(l.text));
    if (closed) return lines[i];
  }
  return null;
}

int _headlineEnd(String text, int start) {
  final newline = text.indexOf('\n', start);
  if (newline == -1) return text.length;
  return newline > start && text[newline - 1] == '\r' ? newline - 1 : newline;
}

String _indentOf(String line) => _indentRegex.firstMatch(line)!.group(0)!;

String _inactiveTimestamp(DateTime now) =>
    dateTimeToSimpleTimestamp(now, true, false).toMarkup();
