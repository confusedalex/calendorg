import 'package:collection/collection.dart';

class OrgHeading {
  final int level;
  final String? keyword;

  OrgHeading({required this.level, required this.keyword});
}

final _levelRegex = RegExp(r'^(\*+) ');

OrgHeading? parseSection(String line, List<String> todoStates) {
  final level = _levelRegex.matchAsPrefix(line);

  if (level == null) return null;

  final words = line.split(' ');

  final keyword = words.length > 1
      ? todoStates.firstWhereOrNull((keyword) => keyword == words.elementAt(1))
      : null;

  return OrgHeading(level: level.group(1)!.length, keyword: keyword);
}
