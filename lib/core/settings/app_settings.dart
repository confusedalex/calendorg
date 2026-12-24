import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../entities/org_entry/org_entry.dart';
import '../../entities/todo_states/todo_states_ignored.dart';
import '../tag_colors/tag_color.dart';

const deadlineWarningChoices = [0, 3, 7, 14, 30];

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.startingDay = StartingDayOfWeek.monday,
    this.tagColors = const [],
    this.todoStates = OrgTodoStatesWithIgnored.defaults,
    this.deadlineWarningDays = 14,
  });

  final ThemeMode themeMode;
  final StartingDayOfWeek startingDay;
  final List<TagColor> tagColors;
  final OrgTodoStatesWithIgnored todoStates;
  final int deadlineWarningDays;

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
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    startingDay: startingDay ?? this.startingDay,
    tagColors: tagColors ?? this.tagColors,
    todoStates: todoStates ?? this.todoStates,
    deadlineWarningDays: deadlineWarningDays ?? this.deadlineWarningDays,
  );
}
