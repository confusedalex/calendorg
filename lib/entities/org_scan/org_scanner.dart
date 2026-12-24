import 'dart:math';

class OrgHeading {
  final int level;
  final String? keyword;
  final String title;
  final List<String> tags;

  OrgHeading({
    required this.level,
    required this.keyword,
    required this.title,
    required this.tags,
  });
}

final _levelRegex = RegExp(r'^(\*+) +');
final _tagsRegex = RegExp(r' (:(?:[A-Za-z0-9_@#%]+:)+)\s*$');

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
    tags: tags,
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
