import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../entities/habit/habit.dart';

class ConsistencyGraph extends StatelessWidget {
  final List<HabitDay> days;

  const ConsistencyGraph(this.days, {super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        for (final day in days)
          Expanded(child: _Day(day, habitDayColor(day, dark: dark), colors)),
      ],
    );
  }
}

class _Day extends StatelessWidget {
  final HabitDay day;
  final Color color;
  final ColorScheme colors;

  const _Day(this.day, this.color, this.colors);

  @override
  Widget build(BuildContext context) {
    final checkColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : Colors.black87;

    return Tooltip(
      message: DateFormat.MMMEd().format(day.date),
      child: Container(
        key: ValueKey('habit-day-${day.date.toIso8601String()}'),
        height: 16,
        margin: const EdgeInsets.symmetric(horizontal: 1),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
          border: day.today
              ? Border.all(color: colors.onSurface, width: 2)
              : null,
        ),
        child: day.done ? Icon(Icons.check, size: 12, color: checkColor) : null,
      ),
    );
  }
}

Color habitDayColor(HabitDay day, {required bool dark}) {
  final (strong, light) = switch ((day.color, dark)) {
    (HabitColor.clear, false) => (0xFF8270F9, 0xFFD6E4FC),
    (HabitColor.ready, false) => (0xFF4DF946, 0xFFACFCA9),
    (HabitColor.alert, false) => (0xFFF5F946, 0xFFFAFCA9),
    (HabitColor.overdue, false) => (0xFFF9372D, 0xFFFC9590),
    (HabitColor.clear, true) => (0xFF0000FF, 0xFF191970),
    (HabitColor.ready, true) => (0xFF228B22, 0xFF006400),
    (HabitColor.alert, true) => (0xFFFFD700, 0xFFB8860B),
    (HabitColor.overdue, true) => (0xFFB22222, 0xFF8B0000),
  };
  return Color(day.light ? light : strong);
}
