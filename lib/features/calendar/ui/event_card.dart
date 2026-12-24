import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart' show isSameDay;

import '../../../core/files/cubit/org_files_cubit.dart';
import '../../../core/settings/settings_cubit.dart';
import '../../../entities/occurrence/occurrence.dart';
import '../../../entities/org_entry/entry_edit.dart';
import '../../../shared/ui/errors.dart';
import '../../../shared/ui/timestamp_format.dart';
import '../../../util.dart';
import '../../event_view/ui/event_view.dart';

class EventCard extends StatelessWidget {
  final Occurrence occurrence;
  final bool swipeToToggle;

  const EventCard(this.occurrence, {super.key, this.swipeToToggle = true});

  @override
  Widget build(BuildContext context) {
    final filesStatus = context.select(
      (OrgFilesCubit cubit) => cubit.state.status,
    );
    final entry = occurrence.entry;
    final keyword = entry.todoKeyword;
    final isDone = context.select(
      (SettingsCubit cubit) => cubit.state.todoStates.done.contains(keyword),
    );
    final tagColor = context.select(
      (SettingsCubit cubit) => cubit.state.tagColorOf(entry),
    );
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final muted = colors.onSurfaceVariant;

    final row = InkWell(
      onTap: () async {
        switch (filesStatus) {
          case OrgFilesStatus.loading:
            showError(context, context.l10n.error_edit_before_loading);
          case OrgFilesStatus.success:
            await showDialog(
              context: context,
              builder: (_) =>
                  EventView(entry: entry, timestamp: occurrence.timestamp),
            );
          case OrgFilesStatus.failure:
            showError(context, context.l10n.error_unknown);
        }
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 84, child: _Time(occurrence)),
            Padding(
              padding: const EdgeInsets.only(top: 7, right: 14),
              child: DecoratedBox(
                key: const Key('EventTagDot'),
                decoration: BoxDecoration(
                  color: isDone ? tagColor.withValues(alpha: 0.35) : tagColor,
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
                      style: textTheme.titleMedium!.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: isDone ? muted : colors.onSurface,
                        height: 1.3,
                      ),
                      children: [
                        if (keyword != null) ...[
                          TextSpan(
                            text: keyword,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              color: isDone ? muted : colors.primary,
                            ),
                          ),
                          const TextSpan(text: ' '),
                        ],
                        TextSpan(
                          text: entry.title,
                          style: isDone
                              ? TextStyle(
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor: muted,
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
                  _Details(occurrence),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (!swipeToToggle ||
        keyword == null ||
        filesStatus != OrgFilesStatus.success) {
      return row;
    }
    final todoStates = context.read<SettingsCubit>().state.todoStates;
    final target = isDone
        ? todoStates.todo.firstOrNull
        : todoStates.done.firstOrNull;
    if (target == null) return row;

    return Dismissible(
      key: ValueKey(('EventSwipe', entry, occurrence.date, occurrence.kind)),
      direction: DismissDirection.startToEnd,
      dismissThresholds: const {DismissDirection.startToEnd: 0.3},
      background: ColoredBox(
        color: isDone ? colors.surfaceContainerHighest : colors.primary,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            spacing: 10,
            children: [
              Icon(
                isDone ? Icons.undo : Icons.check,
                color: isDone ? colors.onSurface : colors.onPrimary,
              ),
              Text(
                isDone ? context.l10n.mark_todo : context.l10n.mark_done,
                style: textTheme.titleMedium!.copyWith(
                  color: isDone ? colors.onSurface : colors.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
      confirmDismiss: (_) async {
        await context.read<OrgFilesCubit>().applyEdit(
          entry,
          EntryEdit(newState: (keyword: target)),
        );
        return false;
      },
      child: row,
    );
  }
}

class _Time extends StatelessWidget {
  final Occurrence occurrence;
  const _Time(this.occurrence);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final localizations = MaterialLocalizations.of(context);
    final use24Hours = MediaQuery.alwaysUse24HourFormatOf(context);
    String format(TimeOfDay time) =>
        localizations.formatTimeOfDay(time, alwaysUse24HourFormat: use24Hours);
    const tabular = [FontFeature.tabularFigures()];
    final main = theme.textTheme.bodyLarge!.copyWith(
      fontWeight: FontWeight.w600,
      fontFeatures: tabular,
      height: 1.45,
    );
    final small = theme.textTheme.bodyMedium!.copyWith(
      color: muted,
      fontFeatures: tabular,
    );

    if (occurrence.isCarriedOver) {
      return Text(
        DateFormat.MMMd().format(occurrence.timestamp.startDateTime),
        style: main.copyWith(color: muted, fontSize: small.fontSize),
        maxLines: 1,
      );
    }

    final (:start, :end) = timesOn(occurrence.timestamp, occurrence.date);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (start != null)
          Text(format(start), style: main, maxLines: 1)
        else if (end != null)
          Text('– ${format(end)}', style: main, maxLines: 1)
        else
          Text(
            context.l10n.all_day,
            style: main.copyWith(color: muted, fontSize: small.fontSize),
            maxLines: 1,
          ),
        if (start != null && end != null)
          Text(format(end), style: small, maxLines: 1),
      ],
    );
  }
}

class _Details extends StatelessWidget {
  final Occurrence occurrence;
  const _Details(this.occurrence);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final entry = occurrence.entry;
    final date = occurrence.date;
    final kind = occurrence.kind;
    final offset = occurrence.dayOffset;
    final shortDate = DateFormat.MMMd();
    final scheduled = entry.scheduled?.startDateTime;
    final deadline = entry.deadline?.startDateTime;

    final parts = <TextSpan>[
      if (rangeDayLabel(l10n, occurrence.timestamp, date) case final range?)
        TextSpan(text: range),
      if (repeatLabel(l10n, occurrence.timestamp) case final repeat?)
        TextSpan(text: repeat),
      if (kind == OccurrenceKind.scheduled)
        TextSpan(
          text: offset > 0 ? l10n.scheduled_days_ago(offset) : l10n.scheduled,
        ),
      if (kind == OccurrenceKind.deadline)
        TextSpan(
          text: switch (offset) {
            > 0 => l10n.days_overdue(offset),
            < 0 => l10n.due_in_days(-offset),
            _ => l10n.deadline,
          },
          style: TextStyle(color: colors.error, fontWeight: FontWeight.w600),
        ),
      if (kind == OccurrenceKind.timestamp &&
          scheduled != null &&
          !isSameDay(scheduled, date))
        TextSpan(text: l10n.scheduled_on(shortDate.format(scheduled))),
      if (kind != OccurrenceKind.deadline &&
          deadline != null &&
          !isSameDay(deadline, date))
        TextSpan(text: l10n.due_on(shortDate.format(deadline))),
      if (entry.tags.isNotEmpty) TextSpan(text: entry.tags.join(', ')),
    ];
    if (parts.isEmpty) return const SizedBox.shrink();

    return Text.rich(
      TextSpan(
        style: Theme.of(
          context,
        ).textTheme.bodyMedium!.copyWith(color: colors.onSurfaceVariant),
        children: [
          for (final (i, part) in parts.indexed) ...[
            if (i > 0) const TextSpan(text: '  ·  '),
            part,
          ],
        ],
      ),
    );
  }
}
