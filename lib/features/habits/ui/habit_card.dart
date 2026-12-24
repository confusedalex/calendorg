import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/files/cubit/org_files_cubit.dart';
import '../../../core/settings/settings_cubit.dart';
import '../../../entities/habit/habit.dart';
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

    return Card(
      elevation: 0,
      color: tagColor,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.only(left: 6),
        child: Material(
          color: colors.surfaceContainerLow,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 4, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          Text.rich(
                            TextSpan(
                              style: theme.textTheme.titleMedium,
                              children: [
                                if (keyword != null)
                                  TextSpan(
                                    text: '$keyword ',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: colors.error,
                                    ),
                                  ),
                                TextSpan(text: entry.title),
                              ],
                            ),
                          ),
                          Row(
                            spacing: 6,
                            children: [
                              Icon(
                                Icons.event_repeat,
                                size: 14,
                                color: colors.onSurfaceVariant,
                              ),
                              Flexible(
                                child: Text(
                                  entry.scheduled!.toMarkup(),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      key: const Key('MarkHabitDone'),
                      tooltip: context.l10n.mark_habit_done,
                      icon: const Icon(Icons.check),
                      onPressed: loading
                          ? null
                          : () => context.read<OrgFilesCubit>().markHabitDone(
                              entry,
                            ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ConsistencyGraph(habit.graph(today)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
