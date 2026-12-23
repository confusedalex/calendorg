class OrgHeading {
  final int level;
  final String? keyword;
  final String title;

  OrgHeading({required this.level, required this.keyword, required this.title});
}

final _levelRegex = RegExp(r'^(\*+) +');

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

  final titleStart = _skipSpaces(line, pos);
  var titleEnd = line.length;
  while (titleEnd > titleStart && line[titleEnd - 1] == ' ') {
    titleEnd--;
  }
  final title = line.substring(titleStart, titleEnd);

  return OrgHeading(
    level: level.group(1)!.length,
    keyword: keyword,
    title: title,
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
