import 'package:collection/collection.dart';
import 'package:org_parser/org_parser.dart';

import '../org_entry/org_entry.dart';

const habitPrecedingDays = 21;
const habitFollowingDays = 7;

enum HabitColor { clear, ready, alert, overdue }

class HabitDay {
  final DateTime date;
  final HabitColor color;
  final bool light;
  final bool done;
  final bool today;

  const HabitDay({
    required this.date,
    required this.color,
    required this.light,
    required this.done,
    required this.today,
  });

  @override
  String toString() =>
      '${color.name}${light ? '-light' : ''}${done ? '*' : ''}'
      '${today ? '!' : ''}';
}

class OrgHabit {
  final OrgEntry entry;
  final int scheduled;
  final int scheduledRepeat;
  final int? deadlineRepeatDays;
  final String repeatType;
  final List<int> doneDays;

  OrgHabit._({
    required this.entry,
    required this.scheduled,
    required this.scheduledRepeat,
    required this.deadlineRepeatDays,
    required this.repeatType,
    required this.doneDays,
  });

  static OrgHabit? of(OrgEntry entry) {
    final doneDates = entry.habitDoneDates;
    if (doneDates == null) return null;

    final (date, modifiers) = switch (entry.scheduled) {
      OrgSimpleTimestamp(:final date, :final modifiers) => (date, modifiers),
      OrgTimeRangeTimestamp(:final date, :final modifiers) => (date, modifiers),
      _ => (null, const <OrgTimestampModifier>[]),
    };
    final repeater = modifiers.firstWhereOrNull((m) => m.isRepeater);
    if (date == null || repeater == null) return null;

    final scheduledRepeat = _durationToDays(repeater.value, repeater.unit);
    if (scheduledRepeat == null || scheduledRepeat <= 0) return null;

    final suffix = repeater.suffix;
    final deadlineRepeat = suffix == null
        ? null
        : _durationToDays(suffix.value, suffix.unit);
    if (suffix != null &&
        (deadlineRepeat == null || deadlineRepeat <= scheduledRepeat)) {
      return null;
    }

    return OrgHabit._(
      entry: entry,
      scheduled: dayNumber(
        DateTime(
          int.parse(date.year),
          int.parse(date.month),
          int.parse(date.day),
        ),
      ),
      scheduledRepeat: scheduledRepeat,
      deadlineRepeatDays: deadlineRepeat,
      repeatType: repeater.prefix,
      doneDays: doneDates.map(dayNumber).toList()..sort(),
    );
  }

  int get deadline => deadlineRepeatDays == null
      ? scheduled
      : scheduled + deadlineRepeatDays! - scheduledRepeat;

  int get deadlineRepeat => deadlineRepeatDays ?? scheduledRepeat;

  int urgency(DateTime today) {
    final now = dayNumber(today);
    var priority = 1000 + (now - scheduled) * 10;
    if (scheduled != deadline && now == deadline) priority += 50;
    final slip = now - (deadline - 1);
    priority += slip > 0 ? slip * 100 : slip * 10;
    return priority;
  }

  List<HabitDay> graph(DateTime today) {
    final now = dayNumber(today);
    final start = now - habitPrecedingDays;
    final end = now + habitFollowingDays;
    final allDone = doneDays;

    var next = 0;
    int? lastDone;
    while (next < allDone.length && allDone[next] < start) {
      lastDone = allDone[next];
      next++;
    }

    final days = <HabitDay>[];
    for (var day = start; day < end; day++) {
      final inThePast = day < now;
      final isToday = day == now;
      final done = next < allDone.length && allDone[next] == day;

      final HabitColor color;
      if (inThePast && lastDone == null && scheduled >= now) {
        color = allDone.isNotEmpty && allDone.first == day
            ? HabitColor.ready
            : HabitColor.clear;
      } else {
        final scheduledThen = inThePast && lastDone != null
            ? _scheduledAt(lastDone, allDone.length - next)
            : null;
        color = _color(day, scheduledThen, done);
      }

      if (done) {
        while (next < allDone.length && allDone[next] == day) {
          lastDone = allDone[next];
          next++;
        }
      }

      final strong = inThePast || isToday;
      final keepStrong = !inThePast || color == HabitColor.overdue || done;
      days.add(
        HabitDay(
          date: dateOfDay(day),
          color: color,
          light: !strong || !keepStrong,
          done: done,
          today: !done && isToday,
        ),
      );
    }
    return days;
  }

  int _scheduledAt(int lastDone, int remainingDone) {
    if (remainingDone == 0) return scheduled;
    switch (repeatType) {
      case '.+':
        return lastDone + scheduledRepeat;
      case '+':
        return scheduled - remainingDone * scheduledRepeat;
    }

    final firstDone = doneDays.first;
    final shift = (scheduled - firstDone) % scheduledRepeat;
    var s = (shift == 0 ? scheduledRepeat : shift) + firstDone;
    if (firstDone == lastDone) return s;
    for (final done in doneDays.skip(1)) {
      final behind = done - s > 0 ? done - s : 0;
      s += (1 + behind ~/ scheduledRepeat) * scheduledRepeat;
      if (done == lastDone) return s;
    }
    return s;
  }

  HabitColor _color(int day, int? scheduledThen, bool done) {
    final scheduledDay = scheduledThen ?? scheduled;
    final deadlineDay = scheduledThen == null
        ? deadline
        : scheduledThen + deadlineRepeat - scheduledRepeat;
    if (day < scheduledDay) return HabitColor.clear;
    if (day < deadlineDay) return HabitColor.ready;
    if (day == deadlineDay) return done ? HabitColor.ready : HabitColor.alert;
    return HabitColor.overdue;
  }
}

List<DateTime> habitDoneDates(
  Iterable<String> lines,
  List<String> doneKeywords,
) {
  final timestamp = r'\[(\d{4})-(\d{2})-(\d{2})[^\]\r\n>]*\]';
  final states = doneKeywords.map(RegExp.escape).join('|');
  final regex = RegExp(
    [
      if (doneKeywords.isNotEmpty) '^\\s*-\\s+State "(?:$states)".*$timestamp',
      '^\\s*-\\s+CLOSING NOTE $timestamp',
    ].join('|'),
  );

  final dates = <DateTime>[];
  for (final line in lines) {
    final match = regex.firstMatch(line);
    if (match == null) continue;
    final offset = match.group(1) != null || doneKeywords.isEmpty ? 1 : 4;
    dates.add(
      DateTime(
        int.parse(match.group(offset)!),
        int.parse(match.group(offset + 1)!),
        int.parse(match.group(offset + 2)!),
      ),
    );
    if (dates.length == habitPrecedingDays + habitFollowingDays) break;
  }
  return dates;
}

int dayNumber(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

DateTime dateOfDay(int day) {
  final utc = DateTime.fromMillisecondsSinceEpoch(
    day * Duration.millisecondsPerDay,
    isUtc: true,
  );
  return DateTime(utc.year, utc.month, utc.day);
}

int? _durationToDays(String value, String unit) {
  final factor = switch (unit) {
    'd' => 1.0,
    'w' => 7.0,
    'm' => 30.4,
    'y' => 365.25,
    _ => null,
  };
  if (factor == null) return null;
  return (int.parse(value) * factor).floor();
}
