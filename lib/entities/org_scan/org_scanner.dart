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

  OrgSection({
    required this.heading,
    required this.start,
    required this.end,
    required this.lines,
    required this.timestamps,
  });
}

final _levelRegex = RegExp(r'^(\*+) +');
final _tagsRegex = RegExp(r' (:(?:[A-Za-z0-9_@#%]+:)+)\s*$');
final _priorityRegex = RegExp(r'\[#([A-Z]|[0-9]{1,2})\]');
final _lineEndRegex = RegExp(r'\r?\n');

const _activeTimestamp = r'<\d{4}-\d{2}-\d{2}(?: [^<>\n]*)?>';
final _timestampRegex = RegExp('$_activeTimestamp(?:--$_activeTimestamp)?');

List<OrgSection> readText(String text, List<String> todoStates) {
  final sections = <OrgSection>[];

  OrgHeading? heading;
  var start = 0;
  var lines = <Line>[];

  void finishSection(int end) {
    final current = heading;
    if (current == null) return;
    sections.add(
      OrgSection(
        heading: current,
        start: start,
        end: end,
        lines: lines,
        timestamps: _findTimestamps(current, start, lines),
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
