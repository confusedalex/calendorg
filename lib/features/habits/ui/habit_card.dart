import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/files/cubit/org_files_cubit.dart';
import '../../../core/settings/settings_cubit.dart';
import '../../../entities/habit/habit.dart';
import '../../../shared/ui/timestamp_format.dart';
import '../../../util.dart';
import 'consistency_graph.dart';

class HabitCard extends StatelessWidget {
  final OrgHabit habit;
  final DateTime today;

  const HabitCard(this.habit, {required this.today, super.key});

  @override
  Widget build(BuildContext context) {
    final entry = habit.entry;
    final loading = context.select(
      (OrgFilesCubit cubit) => cubit.state.status == OrgFilesStatus.loading,
    );
    final tagColor = context.select(
      (SettingsCubit cubit) => cubit.state.tagColorOf(entry),
    );
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final keyword = entry.todoKeyword;
    final l10n = context.l10n;
    final scheduled = entry.scheduled!;
    final maxDays = habit.deadlineRepeatDays;
    final repeat = maxDays != null
        ? l10n.habit_window(habit.scheduledRepeat, maxDays)
        : repeatLabel(l10n, scheduled);
    final details = [
      DateFormat.MMMEd().format(scheduled.startDateTime),
      ?repeat,
      if (entry.tags.isNotEmpty) entry.tags.join(', '),
    ].join('  ·  ');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 7, right: 14),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: tagColor,
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox.square(dimension: 10),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Text.rich(
                      TextSpan(
                        style: theme.textTheme.titleMedium!.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: colors.onSurface,
                          height: 1.3,
                        ),
                        children: [
                          if (keyword != null)
                            TextSpan(
                              text: '$keyword ',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                                color: colors.primary,
                              ),
                            ),
                          TextSpan(text: entry.title),
                        ],
                      ),
                    ),
                    Text(
                      details,
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.outlined(
                key: const Key('MarkHabitDone'),
                tooltip: l10n.mark_habit_done,
                icon: const Icon(Icons.check),
                style: IconButton.styleFrom(
                  side: BorderSide(color: colors.outline),
                  foregroundColor: colors.onSurface,
                ),
                onPressed: loading
                    ? null
                    : () => context.read<OrgFilesCubit>().markHabitDone(entry),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 24, right: 8),
            child: ConsistencyGraph(habit.graph(today)),
          ),
        ],
      ),
    );
  }
}
