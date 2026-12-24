import 'dart:math';

typedef Line = ({int start, String text});
typedef FoundTimestamp = ({int start, String markup});

class OrgHeading {
  final int level;
  final String? keyword;
  final String title;
  final int titleStart;
  final int titleEnd;
  final List<String> tags;
  final String? priority;

  OrgHeading({
    required this.level,
    required this.keyword,
    required this.title,
    required this.tags,
    required this.titleStart,
    required this.titleEnd,
    required this.priority,
  });
}

class OrgSection {
  final OrgHeading heading;
  final int start;
  final int end;
  final List<Line> lines;
  final List<FoundTimestamp> timestamps;
  final FoundTimestamp? scheduled;
  final FoundTimestamp? deadline;

  OrgSection({
    required this.heading,
    required this.start,
    required this.end,
    required this.lines,
    required this.timestamps,
    required this.scheduled,
    required this.deadline,
  });
}

final _levelRegex = RegExp(r'^(\*+) +');
final _tagsRegex = RegExp(r' (:(?:[A-Za-z0-9_@#%]+:)+)\s*$');
final _priorityRegex = RegExp(r'\[#([A-Z]|[0-9]{1,2})\]');
final _lineEndRegex = RegExp(r'\r?\n');

const _activeTimestamp = r'<\d{4}-\d{2}-\d{2}(?: [^<>\n]*)?>';
const _timestampOrRange = '$_activeTimestamp(?:-{1,3}$_activeTimestamp)?';
final _timestampRegex = RegExp(_timestampOrRange);
final _planningLineRegex = RegExp(r'^\s*(?:SCHEDULED|DEADLINE|CLOSED):');
final _planningRegex = RegExp('(SCHEDULED|DEADLINE):\\s*($_timestampOrRange)');
final _ignoredLineRegex = RegExp(r'^\s*(?:#(?:\s|$)|#\+|:(?:\s|$))');
final _drawerStartRegex = RegExp(
  r'^\s*:(?!END:)[\w-]+:\s*$',
  caseSensitive: false,
);
final _drawerEndRegex = RegExp(r'^\s*:END:\s*$', caseSensitive: false);
final _verbatimBlockStartRegex = RegExp(
  r'^\s*#\+begin_(src|example|export|comment)(?:\s|$)',
  caseSensitive: false,
);

List<OrgSection> readText(String text, List<String> todoStates) {
  final sections = <OrgSection>[];

  OrgHeading? heading;
  var start = 0;
  var lines = <Line>[];

  void finishSection(int end) {
    final current = heading;
    if (current == null) return;

    final planningLine =
        lines.isNotEmpty && _planningLineRegex.hasMatch(lines.first.text)
        ? lines.first
        : null;
    final bodyLines = _contentLines(
      planningLine == null ? lines : lines.sublist(1),
    );
    final (:scheduled, :deadline) = _findPlanning(planningLine);

    sections.add(
      OrgSection(
        heading: current,
        start: start,
        end: end,
        lines: lines,
        timestamps: _findTimestamps(current, start, bodyLines),
        scheduled: scheduled,
        deadline: deadline,
      ),
    );
  }

  for (final line in splitLines(text)) {
    final lineHeading = parseSection(line.text, todoStates);
    if (lineHeading != null) {
      finishSection(line.start);
      heading = lineHeading;
      start = line.start;
      lines = [];
    } else if (heading != null) {
      lines.add(line);
    }
  }
  finishSection(text.length);

  return sections;
}

List<Line> _contentLines(List<Line> lines) {
  final content = <Line>[];
  var index = 0;

  while (index < lines.length) {
    final line = lines[index];
    final end = _endOfSkippedPart(line.text);

    if (end == null) {
      if (!_ignoredLineRegex.hasMatch(line.text)) content.add(line);
      index++;
      continue;
    }

    final endIndex = lines.indexWhere((l) => end.hasMatch(l.text), index + 1);
    if (endIndex == -1) {
      content.addAll(_contentLines(lines.sublist(index + 1)));
      break;
    }
    index = endIndex + 1;
  }

  return content;
}

RegExp? _endOfSkippedPart(String line) {
  if (_drawerStartRegex.hasMatch(line)) return _drawerEndRegex;

  final block = _verbatimBlockStartRegex.firstMatch(line);
  if (block == null) return null;
  return RegExp(
    '^\\s*#\\+end_${block.group(1)}(?:\\s|\$)',
    caseSensitive: false,
  );
}

({FoundTimestamp? scheduled, FoundTimestamp? deadline}) _findPlanning(
  Line? line,
) {
  FoundTimestamp? scheduled;
  FoundTimestamp? deadline;
  if (line == null) return (scheduled: null, deadline: null);

  for (final match in _planningRegex.allMatches(line.text)) {
    final markup = match.group(2)!;
    final timestamp = (
      start: line.start + match.end - markup.length,
      markup: markup,
    );
    if (match.group(1) == 'SCHEDULED') {
      scheduled = timestamp;
    } else {
      deadline = timestamp;
    }
  }

  return (scheduled: scheduled, deadline: deadline);
}

List<FoundTimestamp> _findTimestamps(
  OrgHeading heading,
  int sectionStart,
  List<Line> lines,
) {
  List<FoundTimestamp> findIn(String text, int textStart) => [
    for (final match in _timestampRegex.allMatches(text))
      (start: textStart + match.start, markup: match.group(0)!),
  ];

  return [
    ...findIn(heading.title, sectionStart + heading.titleStart),
    for (final line in lines) ...findIn(line.text, line.start),
  ];
}

List<Line> splitLines(String body) {
  var start = 0;

  final newLines = _lineEndRegex.allMatches(body);
  final lines = newLines.map((nl) {
    final line = (start: start, text: body.substring(start, nl.start));
    start = nl.end;

    return line;
  }).toList();

  if (start < body.length) {
    lines.add((start: start, text: body.substring(start, body.length)));
  }
  return lines;
}

OrgHeading? parseSection(String line, List<String> todoStates) {
  final level = _levelRegex.matchAsPrefix(line);
  if (level == null) return null;

  var pos = level.end;

  String? keyword;
  final end = _skipNonSpaces(line, pos);
  final secondWord = line.substring(pos, end);
  if (todoStates.contains(secondWord)) {
    keyword = secondWord;
    pos = end;
  }

  pos = _skipSpaces(line, pos);

  String? priority;
  final priorityMatch = _priorityRegex.matchAsPrefix(line, pos);
  final priorityString = priorityMatch?.group(1);
  if (priorityMatch != null && priorityString != null) {
    final priorityNumber = int.tryParse(priorityString);
    if (priorityNumber == null || priorityNumber <= 64) {
      priority = priorityString;
      pos = priorityMatch.end;
    }
  }

  List<String> tags = const [];
  final tagsMatch = _tagsRegex.firstMatch(line);
  final tagsString = tagsMatch?.group(1);
  if (tagsString != null) {
    tags = tagsString.split(':');
    tags.removeAt(0);
    tags.removeLast();
  }

  final titleStart = _skipSpaces(line, pos);
  var titleEnd = tagsMatch?.start ?? line.length;
  titleEnd = max(titleEnd, titleStart);
  while (titleEnd > titleStart && line[titleEnd - 1] == ' ') {
    titleEnd--;
  }
  final title = line.substring(titleStart, titleEnd);

  return OrgHeading(
    level: level.group(1)!.length,
    keyword: keyword,
    title: title,
    titleStart: titleStart,
    titleEnd: titleEnd,
    tags: tags,
    priority: priority,
  );
}

int _skipSpaces(String line, int from) {
  var pos = from;
  while (pos < line.length && line[pos] == ' ') {
    pos++;
  }
  return pos;
}

int _skipNonSpaces(String line, int from) {
  var pos = from;
  while (pos < line.length && line[pos] != ' ') {
    pos++;
  }
  return pos;
}
