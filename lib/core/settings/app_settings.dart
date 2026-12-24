import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../entities/org_entry/org_entry.dart';
import '../../entities/todo_states/todo_states_ignored.dart';
import '../tag_colors/tag_color.dart';

const deadlineWarningChoices = [0, 3, 7, 14, 30];

enum TimeFormat { system, twelveHour, twentyFourHour }

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.startingDay = StartingDayOfWeek.monday,
    this.tagColors = const [],
    this.todoStates = OrgTodoStatesWithIgnored.defaults,
    this.deadlineWarningDays = 14,
    this.timeFormat = TimeFormat.system,
    this.showDone = true,
  });

  final ThemeMode themeMode;
  final StartingDayOfWeek startingDay;
  final List<TagColor> tagColors;
  final OrgTodoStatesWithIgnored todoStates;
  final int deadlineWarningDays;
  final TimeFormat timeFormat;
  final bool showDone;

  bool isVisible(OrgEntry entry) =>
      showDone || !todoStates.done.contains(entry.todoKeyword);

  Color tagColorOf(OrgEntry entry) => tagColors
      .firstWhere(
        (tagColor) => entry.tags.contains(tagColor.tag),
        orElse: () => TagColor('', untaggedColor),
      )
      .color;

  AppSettings copyWith({
    ThemeMode? themeMode,
    StartingDayOfWeek? startingDay,
    List<TagColor>? tagColors,
    OrgTodoStatesWithIgnored? todoStates,
    int? deadlineWarningDays,
    TimeFormat? timeFormat,
    bool? showDone,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    startingDay: startingDay ?? this.startingDay,
    tagColors: tagColors ?? this.tagColors,
    todoStates: todoStates ?? this.todoStates,
    deadlineWarningDays: deadlineWarningDays ?? this.deadlineWarningDays,
    timeFormat: timeFormat ?? this.timeFormat,
    showDone: showDone ?? this.showDone,
  );
}
