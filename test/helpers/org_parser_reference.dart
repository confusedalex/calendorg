import 'package:calendorg/entities/org_entry/org_entry.dart';
import 'package:org_parser/org_parser.dart';

typedef EntrySummary = List<Object?>;

EntrySummary summarize(OrgEntry entry) => [
  entry.todoKeyword,
  entry.title,
  entry.tags,
  entry.timestamps.map((t) => t.toMarkup()).toList(),
  entry.scheduled?.toMarkup(),
  entry.deadline?.toMarkup(),
];

List<EntrySummary> referenceEntries(
  String markup, {
  List<String> todo = const ['TODO'],
  List<String> done = const ['DONE'],
  Set<String> ignored = const {},
}) {
  final document =
      OrgParserDefinition(
            todoStates: [
              OrgTodoStates(todo: [...todo, ...ignored], done: done),
            ],
          ).build().parse(markup).value
          as OrgDocument;
  final summaries = <EntrySummary>[];

  void visit(OrgSection section, List<String> inheritedTags) {
    final tags = [...inheritedTags, ...section.tags];
    final keyword = section.headline.keyword?.value;

    if (!ignored.contains(keyword)) {
      final timestamps = _timestampsOf(section);
      final (scheduled, deadline) = _planningOf(section);
      if (timestamps.isNotEmpty ||
          scheduled != null ||
          deadline != null ||
          keyword != null) {
        summaries.add([
          keyword,
          (section.headline.rawTitle ?? '')
              .replaceAll(_timestampRegExp, '')
              .replaceAll(RegExp(r'\s+'), ' ')
              .trim(),
          tags,
          timestamps.map((t) => t.toMarkup()).toList(),
          scheduled,
          deadline,
        ]);
      }
    }

    for (final child in section.sections) {
      visit(child, tags);
    }
  }

  for (final section in document.sections) {
    visit(section, const []);
  }
  return summaries;
}

final _timestampRegExp = RegExp(
  r'\s?<[0-9]{4}-[0-9]{2}-[0-9]{2}[^>]*>(--<[0-9]{4}-[0-9]{2}-[0-9]{2}[^>]*>)?',
);

Iterable<OrgNode> _ownChildren(OrgSection section) =>
    section.children.takeWhile((child) => child is! OrgSection);

List<OrgTimestamp> _timestampsOf(OrgSection section) {
  final found = <OrgTimestamp>[];
  final skipped = Set<OrgNode>.identity();
  var ignoreNTimestamps = 0;

  bool visitor(OrgNode node) {
    if (skipped.contains(node)) return true;
    switch (node) {
      case OrgProperty() || OrgDrawer() || OrgPlanningEntry():
        node.visit<OrgTimestamp>(skipped.add);
      case OrgDateRangeTimestamp():
        ignoreNTimestamps = 2;
        if (node.isActive) found.add(node);
      case OrgSimpleTimestamp():
        if (ignoreNTimestamps > 0) {
          ignoreNTimestamps -= 1;
          break;
        }
        if (node.isActive) found.add(node);
      case OrgTimeRangeTimestamp():
        if (node.isActive) found.add(node);
    }
    return true;
  }

  for (final child in _ownChildren(section)) {
    child.visit(visitor);
  }
  return found;
}

(String?, String?) _planningOf(OrgSection section) {
  String? scheduled;
  String? deadline;
  for (final child in _ownChildren(section)) {
    child.visit((OrgNode node) {
      if (node case OrgPlanningEntry(:final keyword, :final value)) {
        switch (keyword.content) {
          case 'SCHEDULED:':
            scheduled = value.toMarkup();
          case 'DEADLINE:':
            deadline = value.toMarkup();
        }
      }
      return true;
    });
  }
  return (scheduled, deadline);
}
