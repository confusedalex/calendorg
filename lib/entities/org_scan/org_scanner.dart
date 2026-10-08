import 'package:collection/collection.dart';

class OrgResult {
  final int level;
  final String? keyword;

  OrgResult({required this.level, required this.keyword});
}

const knownStates = ['TODO', 'WAIT', 'DONE'];

OrgResult parseSection(String markup, List<String> todoStates) {
  final words = markup.split(' ');
  final level = words.first.length;
  final keyword = todoStates.firstWhereOrNull(
    (keyword) => keyword == words.elementAt(1),
  );

  return OrgResult(level: level, keyword: keyword);
}
