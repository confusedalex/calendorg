import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/files/cubit/org_files_cubit.dart';
import '../../../entities/habit/habit.dart';
import '../../../util.dart';
import 'habit_card.dart';

class HabitsPage extends StatelessWidget {
  final DateTime? today;

  const HabitsPage({super.key, this.today});

  @override
  Widget build(BuildContext context) {
    final entries = context.select(
      (OrgFilesCubit cubit) => cubit.state.entries,
    );
    final now = today ?? DateTime.now();
    final habits = entries.map(OrgHabit.of).nonNulls.toList()
      ..sort((a, b) => b.urgency(now).compareTo(a.urgency(now)));
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: context.read<OrgFilesCubit>().reload,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Text(
                context.l10n.nav_habits,
                style: theme.textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (habits.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 12,
                    children: [
                      Icon(
                        Icons.event_repeat,
                        size: 48,
                        color: theme.colorScheme.outline,
                      ),
                      Text(
                        context.l10n.no_habits,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverList.list(
              children: [
                for (final habit in habits) HabitCard(habit, today: now),
              ],
            ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 16)),
        ],
      ),
    );
  }
}
