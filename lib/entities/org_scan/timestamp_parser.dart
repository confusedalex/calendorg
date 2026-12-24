import 'package:org_parser/org_parser.dart';

OrgTimestamp parseActiveTimestamp(String markup) =>
    tryParseTimestamp(markup) ??
    (throw FormatException('Not a timestamp', markup));

OrgTimestamp? tryParseTimestamp(String markup) {
  final match = _timestampRegex.firstMatch(markup);
  if (match == null) return null;

  final start = _parseSingle(match.group(1)!);
  final delimiter = match.group(2);
  if (start == null || delimiter == null) return start;

  final end = _parseSingle(match.group(3)!);
  if (end == null || end.isActive != start.isActive) return null;
  return OrgDateRangeTimestamp(start, delimiter, end);
}

OrgTimestamp? _parseSingle(String markup) {
  final prefix = markup[0];
  final suffix = markup[markup.length - 1];
  if (prefix == '<' ? suffix != '>' : suffix != ']') return null;

  final match = _bodyRegex.firstMatch(markup.substring(1, markup.length - 1));
  if (match == null) return null;

  final date = (
    year: match.group(1)!,
    month: match.group(2)!,
    day: match.group(3)!,
    dayName: match.group(4),
  );
  final modifiers = [
    for (final modifier in _modifierRegex.allMatches(match.group(9)!))
      _modifierOf(modifier),
  ];

  final hour = match.group(5);
  final OrgTime? time = hour == null
      ? null
      : (hour: hour, minute: match.group(6)!);
  final endHour = match.group(7);
  if (endHour == null) {
    return OrgSimpleTimestamp(prefix, date, time, modifiers, suffix);
  }
  return OrgTimeRangeTimestamp(
    prefix,
    date,
    time!,
    (hour: endHour, minute: match.group(8)!),
    modifiers,
    suffix,
  );
}

OrgTimestampModifier _modifierOf(RegExpMatch match) {
  final repeaterPrefix = match.group(1);
  if (repeaterPrefix != null) {
    final habitValue = match.group(4);
    return OrgTimestampModifier(
      repeaterPrefix,
      match.group(2)!,
      match.group(3)!,
      habitValue == null
          ? null
          : (delimiter: '/', value: habitValue, unit: match.group(5)!),
    );
  }
  return OrgTimestampModifier(
    match.group(6)!,
    match.group(7)!,
    match.group(8)!,
    null,
  );
}

final _timestampRegex = RegExp(
  r'^([<\[][^<>\[\]]*[>\]])(?:(-{1,3})([<\[][^<>\[\]]*[>\]]))?$',
);

const _modifier =
    r'(\+\+|\.\+|\+)(\d+)([hdwmy])(?:/(\d+)([hdwmy]))?|(--|-)(\d+)([hdwmy])';

final _bodyRegex = RegExp(
  r'^\s*(\d{4})-(\d{2})-(\d{2})'
  r'(?:\s*([^\s+\-\]>\d]+))?'
  r'(?:\s*(\d{1,2}):(\d{2})(?:-(\d{1,2}):(\d{2}))?)?'
  '((?:\\s*(?:$_modifier)){0,2})'
  r'\s*$',
);

final _modifierRegex = RegExp(_modifier);
