import 'package:dart_mappable/dart_mappable.dart';
import 'package:org_parser/org_parser.dart';

import '../timestamp.dart';
import 'org_entry_locator.dart';

part 'org_entry.mapper.dart';

@MappableClass(includeCustomMappers: [OrgTimestampMapper()])
class OrgEntry with OrgEntryMappable {
  final OrgEntryLocator locator;
  final String filePath;
  final String fileHash;
  final String? todoKeyword;
  final bool containsTimestampInHeadline;
  final String title;
  final List<String> tags;
  final List<OrgTimestamp> timestamps;
  final OrgTimestamp? scheduled;
  final OrgTimestamp? deadline;

  List<OrgTimestamp> get unifiedTimestamps => [
    ...timestamps,
    ?scheduled,
    ?deadline,
  ];

  OrgEntry({
    required this.locator,
    required this.todoKeyword,
    required this.containsTimestampInHeadline,
    required this.title,
    required this.tags,
    required this.timestamps,
    this.scheduled,
    this.deadline,
    required this.filePath,
    required this.fileHash,
  });
}
