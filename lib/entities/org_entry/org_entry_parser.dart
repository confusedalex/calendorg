import 'package:org_parser/org_parser.dart' show OrgTimestamp;

import '../habit/habit.dart';
import '../org_scan/org_scanner.dart';
import '../org_scan/timestamp_parser.dart';
import 'org_entry.dart';

final _whitespaceRegex = RegExp(r'\s+');

List<OrgEntry> parseEntries(
  String text, {
  required String filePath,
  required String fileHash,
  required List<String> keywords,
  List<String> doneKeywords = const [],
  Set<String> ignored = const {},
}) {
  final entries = <OrgEntry>[];
  final ancestors = <OrgSection>[];

  for (final section in readText(text, keywords)) {
    while (ancestors.isNotEmpty &&
        ancestors.last.heading.level >= section.heading.level) {
      ancestors.removeLast();
    }
    final tags = [
      for (final ancestor in ancestors) ...ancestor.heading.tags,
      ...section.heading.tags,
    ];
    ancestors.add(section);

    if (ignored.contains(section.heading.keyword)) continue;
    final entry = _entryOf(section, tags, filePath, fileHash, doneKeywords);
    if (entry != null) entries.add(entry);
  }

  return entries;
}

OrgEntry? _entryOf(
  OrgSection section,
  List<String> tags,
  String filePath,
  String fileHash,
  List<String> doneKeywords,
) {
  final heading = section.heading;
  final titleRange = OrgTextRange(
    section.start + heading.titleStart,
    section.start + heading.titleEnd,
  );

  final timestamps = <OrgTimestamp>[];
  final ranges = <OrgTextRange>[];
  for (final found in section.timestamps) {
    final timestamp = tryParseTimestamp(found.markup);
    if (timestamp == null) continue;
    timestamps.add(timestamp);
    ranges.add(_rangeOf(found));
  }

  final scheduled = _parse(section.scheduled);
  final deadline = _parse(section.deadline);

  if (timestamps.isEmpty &&
      scheduled == null &&
      deadline == null &&
      heading.keyword == null) {
    return null;
  }

  return OrgEntry(
    filePath: filePath,
    fileHash: fileHash,
    todoKeyword: heading.keyword,
    title: _titleWithout(
      heading.title,
      titleRange,
      ranges.where(titleRange.contains),
    ),
    tags: tags,
    timestamps: timestamps,
    scheduled: scheduled?.$1,
    deadline: deadline?.$1,
    titleRange: titleRange,
    timestampRanges: [...ranges, ?scheduled?.$2, ?deadline?.$2],
    habitDoneDates: section.property('STYLE') == 'habit'
        ? habitDoneDates(section.lines.map((line) => line.text), doneKeywords)
        : null,
  );
}

OrgTextRange _rangeOf(FoundTimestamp found) =>
    OrgTextRange(found.start, found.start + found.markup.length);

(OrgTimestamp, OrgTextRange)? _parse(FoundTimestamp? found) {
  if (found == null) return null;
  final timestamp = tryParseTimestamp(found.markup);
  if (timestamp == null) return null;
  return (timestamp, _rangeOf(found));
}

String _titleWithout(
  String title,
  OrgTextRange titleRange,
  Iterable<OrgTextRange> timestamps,
) {
  final buffer = StringBuffer();
  var pos = 0;
  for (final range in timestamps) {
    buffer
      ..write(title.substring(pos, range.start - titleRange.start))
      ..write(' ');
    pos = range.end - titleRange.start;
  }
  buffer.write(title.substring(pos));

  return buffer.toString().replaceAll(_whitespaceRegex, ' ').trim();
}
