import 'package:flutter/material.dart';
import 'package:org_parser/org_parser.dart';

import '../habit/habit.dart';
import '../org_entry/org_entry.dart';
import 'occurrence.dart';
import 'occurrence_generator.dart';

List<Occurrence> occurrencesInRange(
  List<OrgEntry> entries,
  DateTimeRange window,
) {
  final start = dayKeyOf(window.start);
  final end = dayKeyOf(window.end);

  return entries
      .where((entry) => OrgHabit.of(entry) == null)
      .expand<Occurrence>((entry) => occurrencesForInDays(entry, start, end))
      .toList()
    ..sort((a, b) => a.date.compareTo(b.date));
}

List<Occurrence> dueHabitsOn(List<OrgEntry> entries, DateTime today) => [
  for (final entry in entries)
    if (OrgHabit.of(entry) case final habit?
        when habit.scheduled <= dayNumber(today))
      Occurrence(
        entry: entry,
        date: DateTime(today.year, today.month, today.day),
        kind: OccurrenceKind.scheduled,
        timestamp: entry.scheduled!,
      ),
];

List<Occurrence> overdueOn(
  List<OrgEntry> entries,
  DateTime today, {
  required List<String> doneKeywords,
}) {
  final day = DateTime(today.year, today.month, today.day);
  final todayNumber = dayNumber(day);
  return [
    for (final entry in entries)
      if (!doneKeywords.contains(entry.todoKeyword) &&
          OrgHabit.of(entry) == null)
        for (final (kind, timestamp) in [
          (OccurrenceKind.scheduled, entry.scheduled),
          (OccurrenceKind.deadline, entry.deadline),
        ])
          if (timestamp != null &&
              dayNumber(timestamp.startDateTime) < todayNumber)
            Occurrence(
              entry: entry,
              date: day,
              kind: kind,
              timestamp: timestamp,
              dayOffset: todayNumber - dayNumber(timestamp.startDateTime),
            ),
  ];
}

List<Occurrence> deadlineWarningsOn(
  List<OrgEntry> entries,
  DateTime today, {
  required List<String> doneKeywords,
  required int warningDays,
}) {
  final day = DateTime(today.year, today.month, today.day);
  final todayNumber = dayNumber(day);
  return [
    for (final entry in entries)
      if (entry.deadline case final deadline?
          when !doneKeywords.contains(entry.todoKeyword) &&
              OrgHabit.of(entry) == null)
        if (dayNumber(deadline.startDateTime) - todayNumber case final left
            when left > 0 && left <= (_warningDelayOf(deadline) ?? warningDays))
          Occurrence(
            entry: entry,
            date: day,
            kind: OccurrenceKind.deadline,
            timestamp: deadline,
            dayOffset: -left,
          ),
  ];
}

int? _warningDelayOf(OrgTimestamp timestamp) {
  final modifiers = switch (timestamp) {
    OrgSimpleTimestamp(:final modifiers) => modifiers,
    OrgTimeRangeTimestamp(:final modifiers) => modifiers,
    OrgDateRangeTimestamp() => const <OrgTimestampModifier>[],
  };
  final delay = modifiers.where((m) => m.isDelay).firstOrNull;
  final value = int.tryParse(delay?.value ?? '');
  if (delay == null || value == null) return null;
  return switch (delay.unit) {
    'w' => value * 7,
    'm' => value * 30,
    'y' => value * 365,
    'h' => 0,
    _ => value,
  };
}

List<Occurrence> agendaOccurrences(
  List<OrgEntry> entries,
  DateTime now, {
  required int days,
  required List<String> doneKeywords,
  int warningDays = 0,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final carriedOver = [
    ...overdueOn(entries, today, doneKeywords: doneKeywords),
    ...deadlineWarningsOn(
      entries,
      today,
      doneKeywords: doneKeywords,
      warningDays: warningDays,
    ),
  ];
  bool isCarriedOver(Occurrence o) =>
      carriedOver.any((c) => identical(c.entry, o.entry) && c.kind == o.kind);

  return [
    ...carriedOver,
    ...dueHabitsOn(entries, today),
    ...occurrencesInRange(
      entries,
      DateTimeRange(
        start: today,
        end: today.add(Duration(days: days)),
      ),
    ).where(
      (o) => !(dayNumber(o.date) == dayNumber(today) && isCarriedOver(o)),
    ),
  ]..sort((a, b) => a.date.compareTo(b.date));
}

String dateKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

Map<String, List<Occurrence>> occurrencesByDateInRange(
  List<OrgEntry> entries,
  List<DateTimeRange> windows,
) {
  final map = <String, List<Occurrence>>{};
  for (final window in windows) {
    for (final occurrence in occurrencesInRange(entries, window)) {
      (map[dateKey(occurrence.date)] ??= []).add(occurrence);
    }
  }
  return map;
}
