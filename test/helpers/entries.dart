import 'package:calendorg/entities/org_entry/org_entry.dart';
import 'package:calendorg/entities/org_entry/org_entry_parser.dart' as parser;

List<OrgEntry> parseEntries(
  String markup, {
  Set<String> ignored = const {},
  List<String> keywords = const ['TODO', 'DONE'],
  List<String> doneKeywords = const ['DONE'],
  String filePath = 'test.org',
  String fileHash = 'hash',
}) => parser.parseEntries(
  markup,
  filePath: filePath,
  fileHash: fileHash,
  keywords: [...keywords, ...ignored],
  doneKeywords: doneKeywords,
  ignored: ignored,
);
