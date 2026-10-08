class OrgResult {
  final int level;

  OrgResult({required this.level});
}

OrgResult parseSection(String markup) {
  final words = markup.split(' ');
  final level = words.first.length;

  return OrgResult(level: level);
}
