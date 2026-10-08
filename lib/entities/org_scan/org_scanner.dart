import 'package:collection/collection.dart';

class OrgHeading {
  final int level;
  final String? keyword;

  OrgHeading({required this.level, required this.keyword});
}

const knownStates = ['TODO', 'WAIT', 'DONE'];

OrgHeading parseSection(String markup, List<String> todoStates) {
  final words = markup.split(' ');
  final level = words.first.length;
  final keyword = todoStates.firstWhereOrNull(
    (keyword) => keyword == words.elementAt(1),
  );

  return OrgHeading(level: level, keyword: keyword);
}
