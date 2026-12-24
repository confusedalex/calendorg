import 'package:org_parser/org_parser.dart';

import 'org_entry.dart';

class EntryEdit {
  final String? newTitle;
  final OrgTimestamp? oldTimestamp;
  final OrgTimestamp? newTimestamp;
  final ({String? keyword})? newState;

  const EntryEdit({
    this.newTitle,
    this.oldTimestamp,
    this.newTimestamp,
    this.newState,
  });

  bool get isEmpty =>
      newTitle == null && newTimestamp == null && newState == null;
}

final _whitespaceRegex = RegExp(r'\s+');

String? applyEntryEdit(String text, OrgEntry entry, EntryEdit edit) {
  final ranges = entry.timestampRanges;
  var target = _indexOfTarget(entry, edit);
  final replacements = <(OrgTextRange, String)>[];

  String markupAt(int index) =>
      index == target ? edit.newTimestamp!.toMarkup() : ranges[index].of(text);

  final newTitle = edit.newTitle;
  if (newTitle != null) {
    final titleRange = entry.titleRange;
    final headlineTimestamps = [
      for (var i = 0; i < ranges.length; i++)
        if (titleRange.contains(ranges[i])) i,
    ];
    final title = [
      newTitle.replaceAll(_whitespaceRegex, ' ').trim(),
      ...headlineTimestamps.map(markupAt),
    ].where((part) => part.isNotEmpty).join(' ');

    replacements.add((titleRange, _separated(text, titleRange, title)));
    if (headlineTimestamps.contains(target)) target = null;
  }
  if (target != null) {
    replacements.add((ranges[target], edit.newTimestamp!.toMarkup()));
  }
  if (replacements.isEmpty) return null;

  replacements.sort((a, b) => b.$1.start.compareTo(a.$1.start));
  return replacements.fold<String>(
    text,
    (text, replacement) => text.replaceRange(
      replacement.$1.start,
      replacement.$1.end,
      replacement.$2,
    ),
  );
}

int? _indexOfTarget(OrgEntry entry, EntryEdit edit) {
  final old = edit.oldTimestamp;
  if (old == null || edit.newTimestamp == null) return null;

  final timestamps = entry.unifiedTimestamps;
  var index = timestamps.indexWhere((t) => identical(t, old));
  if (index == -1) {
    final markup = old.toMarkup();
    index = timestamps.indexWhere((t) => t.toMarkup() == markup);
  }
  return index == -1 ? null : index;
}

String _separated(String text, OrgTextRange range, String replacement) {
  if (replacement.isEmpty) return replacement;
  bool isSpace(int index) => _whitespaceRegex.hasMatch(text[index]);

  final before = range.start > 0 && !isSpace(range.start - 1) ? ' ' : '';
  final after = range.end < text.length && !isSpace(range.end) ? ' ' : '';
  return '$before$replacement$after';
}
