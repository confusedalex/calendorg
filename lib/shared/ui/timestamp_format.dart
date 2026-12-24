import 'package:flutter/material.dart';
import 'package:org_parser/org_parser.dart';
import 'package:table_calendar/table_calendar.dart' show isSameDay;

import '../../entities/occurrence/occurrence.dart';
import '../../l10n/calendorg_localizations.dart';
import '../../util.dart';

({TimeOfDay? start, TimeOfDay? end}) timesOn(
  OrgTimestamp timestamp,
  DateTime day,
) => switch (timestamp) {
  OrgSimpleTimestamp(:final time) => (start: time?.timeOfDay, end: null),
  OrgTimeRangeTimestamp(:final timeStart, :final timeEnd) => (
    start: timeStart.timeOfDay,
    end: timeEnd.timeOfDay,
  ),
  OrgDateRangeTimestamp(:final start, :final end) => (
    start: isSameDay(start.startDateTime, day) ? _firstTime(start) : null,
    end: isSameDay(end.endDateTime, day) ? _lastTime(end) : null,
  ),
};

TimeOfDay? _firstTime(OrgTimestamp timestamp) => switch (timestamp) {
  OrgSimpleTimestamp(:final time) => time?.timeOfDay,
  OrgTimeRangeTimestamp(:final timeStart) => timeStart.timeOfDay,
  OrgDateRangeTimestamp() => null,
};

TimeOfDay? _lastTime(OrgTimestamp timestamp) => switch (timestamp) {
  OrgSimpleTimestamp(:final time) => time?.timeOfDay,
  OrgTimeRangeTimestamp(:final timeEnd) => timeEnd.timeOfDay,
  OrgDateRangeTimestamp() => null,
};

int compareByTimeOfDay(Occurrence a, Occurrence b) {
  int minutes(Occurrence o) {
    if (o.isCarriedOver) return -2;
    final start = timesOn(o.timestamp, o.date).start;
    return start == null ? -1 : start.hour * 60 + start.minute;
  }

  return minutes(a).compareTo(minutes(b));
}

String? rangeDayLabel(
  CalendorgLocalizations l10n,
  OrgTimestamp timestamp,
  DateTime day,
) {
  if (timestamp is! OrgDateRangeTimestamp) return null;
  final start = _dayNumber(timestamp.startDateTime);
  final end = _dayNumber(timestamp.endDateTime);
  final total = end - start + 1;
  if (total < 2) return null;
  return l10n.range_day(_dayNumber(day) - start + 1, total);
}

String? repeatLabel(CalendorgLocalizations l10n, OrgTimestamp timestamp) {
  final modifiers = switch (timestamp) {
    OrgSimpleTimestamp(:final modifiers) => modifiers,
    OrgTimeRangeTimestamp(:final modifiers) => modifiers,
    OrgDateRangeTimestamp() => const <OrgTimestampModifier>[],
  };
  final repeater = modifiers.where((m) => m.isRepeater).firstOrNull;
  final count = int.tryParse(repeater?.value ?? '');
  if (repeater == null || count == null || count <= 0) return null;
  return switch (repeater.unit) {
    'h' => l10n.repeat_hours(count),
    'd' => l10n.repeat_days(count),
    'w' => l10n.repeat_weeks(count),
    'm' => l10n.repeat_months(count),
    'y' => l10n.repeat_years(count),
    _ => null,
  };
}

int _dayNumber(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;
