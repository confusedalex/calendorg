import 'package:dart_mappable/dart_mappable.dart';
import 'package:org_parser/org_parser.dart';

import '../timestamp.dart';

part 'org_entry.mapper.dart';

@MappableClass(includeCustomMappers: [OrgTimestampMapper()])
class OrgEntry with OrgEntryMappable {
  final String filePath;
  final String fileHash;
  final String? todoKeyword;
  final String title;
  final List<String> tags;
  final List<OrgTimestamp> timestamps;
  final OrgTimestamp? scheduled;
  final OrgTimestamp? deadline;
  final OrgTextRange titleRange;
  final List<OrgTextRange> timestampRanges;
  final List<DateTime>? habitDoneDates;

  List<OrgTimestamp> get unifiedTimestamps => [
    ...timestamps,
    ?scheduled,
    ?deadline,
  ];

  OrgEntry({
    required this.filePath,
    required this.fileHash,
    required this.todoKeyword,
    required this.title,
    required this.tags,
    required this.timestamps,
    this.scheduled,
    this.deadline,
    required this.titleRange,
    required this.timestampRanges,
    this.habitDoneDates,
  });
}

@MappableClass()
class OrgTextRange with OrgTextRangeMappable {
  final int start;
  final int end;

  const OrgTextRange(this.start, this.end);

  bool contains(OrgTextRange other) => start <= other.start && other.end <= end;

  String of(String text) => text.substring(start, end);
}
