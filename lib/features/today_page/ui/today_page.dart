import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/files/cubit/org_files_cubit.dart';
import '../../../core/settings/settings_cubit.dart';
import '../../../entities/occurrence/occurrence_getter.dart';
import '../../../shared/ui/page_title.dart';
import '../../../shared/ui/timestamp_format.dart';
import '../../../util.dart';
import '../../calendar/ui/event_card.dart';
import '../../settings/agenda_files/ui/agenda_page.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    final entries = context.select(
      (OrgFilesCubit cubit) => cubit.state.entries,
    );
    final needsSetup = context.select(
      (OrgFilesCubit cubit) =>
          cubit.state.status != OrgFilesStatus.loading &&
          (cubit.state.directory == null ||
              cubit.state.filePaths.isEmpty && cubit.state.inboxFile == null),
    );
    final doneKeywords = context.select(
      (SettingsCubit cubit) => cubit.state.todoStates.done,
    );
    final warningDays = context.select(
      (SettingsCubit cubit) => cubit.state.deadlineWarningDays,
    );
    const days = 3;
    final isVisible = context.select(
      (SettingsCubit cubit) => cubit.state.isVisible,
    );
    final occurrences = agendaOccurrences(
      entries,
      DateTime.now(),
      days: days,
      doneKeywords: doneKeywords,
      warningDays: warningDays,
    ).where((o) => isVisible(o.entry)).toList();
    final byDay = groupBy(occurrences, (o) => dateKey(o.date));
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: context.read<OrgFilesCubit>().reload,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: PageTitle(context.l10n.next_days(days))),
          if (needsSetup)
            const SliverFillRemaining(hasScrollBody: false, child: _SetupHint())
          else if (occurrences.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(
                  context.l10n.no_upcoming_events(days),
                  style: theme.textTheme.bodyLarge!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          for (final dayOccurrences in byDay.values) ...[
            SliverToBoxAdapter(child: _DayHeader(dayOccurrences.first.date)),
            SliverList.list(
              children: (dayOccurrences..sort(compareByTimeOfDay))
                  .map(EventCard.new)
                  .toList(),
            ),
          ],
          const SliverPadding(padding: EdgeInsets.only(bottom: 16)),
        ],
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  final DateTime day;
  const _DayHeader(this.day);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = dayLabel(context, day);
    final isRelative =
        label == context.l10n.today || label == context.l10n.tomorrow;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: 8,
        children: [
          Text(
            label,
            style: theme.textTheme.titleMedium!.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (isRelative)
            Text(
              DateFormat.MMMEd().format(day),
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
    );
  }
}

class _SetupHint extends StatelessWidget {
  const _SetupHint();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text(
              context.l10n.setup_hint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AgendaPage()),
              ),
              child: Text(context.l10n.choose_files),
            ),
          ],
        ),
      ),
    );
  }
}
