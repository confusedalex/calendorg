import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/files/cubit/org_files_cubit.dart';
import '../../../core/settings/settings_cubit.dart';
import '../../../entities/occurrence/occurrence_getter.dart';
import '../../../shared/ui/timestamp_format.dart';
import '../../../util.dart';
import '../../new_section/ui/new_section_dialog.dart';
import '../model/calendar_cubit.dart';
import 'event_card.dart';
import 'event_markers.dart';

class CalendarView extends StatelessWidget {
  const CalendarView({super.key});

  @override
  Widget build(BuildContext context) {
    final focusedDay = context.select(
      (CalendarCubit cubit) => cubit.state.focusedDay,
    );
    final selectedDate = context.select(
      (CalendarCubit cubit) => cubit.state.selectedDate,
    );
    final calendarFormat = context.select(
      (CalendarCubit cubit) => cubit.state.calendarFormat,
    );
    final startingDay = context.select(
      (SettingsCubit cubit) => cubit.state.startingDay,
    );
    final allByDate = context.select(
      (CalendarCubit cubit) => cubit.state.occurrencesByDate,
    );
    final isVisible = context.select(
      (SettingsCubit cubit) => cubit.state.isVisible,
    );
    final occurrencesByDate = {
      for (final MapEntry(:key, :value) in allByDate.entries)
        key: [
          for (final o in value)
            if (isVisible(o.entry)) o,
        ],
    };
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final dayText = textTheme.bodyLarge!.copyWith(
      fontSize: 17,
      fontWeight: FontWeight.w500,
      color: colors.onSurface,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    const circle = BoxDecoration(shape: BoxShape.circle);
    final dayEvents = [...?occurrencesByDate[dateKey(selectedDate)]]
      ..sort(compareByTimeOfDay);
    final addEvent = _AddEventRow(selectedDate);
    return Scaffold(
      body: Column(
        children: [
          _Header(focusedDay: focusedDay, format: calendarFormat),
          TableCalendar(
            firstDay: DateTime.utc(1900),
            lastDay: DateTime.utc(2100),
            focusedDay: focusedDay,
            headerVisible: false,
            onPageChanged: context.read<CalendarCubit>().focusDate,
            startingDayOfWeek: startingDay,
            selectedDayPredicate: (day) {
              return isSameDay(selectedDate, day);
            },
            onDaySelected: (selectedDate, _) =>
                context.read<CalendarCubit>().selectDate(selectedDate),
            calendarFormat: calendarFormat,
            onFormatChanged: context.read<CalendarCubit>().changeFormat,
            eventLoader: (day) => occurrencesByDate[dateKey(day)] ?? [],
            rowHeight: 60,
            daysOfWeekHeight: 32,
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle: textTheme.labelLarge!.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
              weekendStyle: textTheme.labelLarge!.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            calendarStyle: CalendarStyle(
              cellMargin: const EdgeInsets.fromLTRB(4, 2, 4, 14),
              defaultTextStyle: dayText,
              weekendTextStyle: dayText.copyWith(
                color: colors.onSurfaceVariant,
              ),
              outsideTextStyle: dayText.copyWith(color: colors.outline),
              todayDecoration: circle.copyWith(
                border: Border.all(color: colors.primary, width: 2),
              ),
              todayTextStyle: dayText.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w800,
              ),
              selectedDecoration: circle.copyWith(color: colors.onSurface),
              selectedTextStyle: dayText.copyWith(
                color: colors.surface,
                fontWeight: FontWeight.w700,
              ),
            ),
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, day, events) {
                if (events.isEmpty) return null;
                return EventMarkers(
                  occurrences: occurrencesByDate[dateKey(day)] ?? [],
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          const Divider(),
          Expanded(
            child: GestureDetector(
              key: const Key('DayList'),
              behavior: HitTestBehavior.translucent,
              onHorizontalDragEnd: (details) {
                final velocity = details.primaryVelocity ?? 0;
                if (velocity.abs() < 300) return;
                context.read<CalendarCubit>().selectDate(
                  DateTime(
                    selectedDate.year,
                    selectedDate.month,
                    selectedDate.day + (velocity < 0 ? 1 : -1),
                  ),
                );
              },
              child: RefreshIndicator(
                onRefresh: context.read<OrgFilesCubit>().reload,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    if (dayEvents.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 8,
                            children: [
                              Text(
                                context.l10n.no_events,
                                style: textTheme.bodyLarge!.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              addEvent,
                            ],
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.only(top: 6, bottom: 16),
                        sliver: SliverList.list(
                          children: [
                            for (final occurrence in dayEvents)
                              EventCard(occurrence, swipeToToggle: false),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 4),
                                child: addEvent,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddEventRow extends StatelessWidget {
  final DateTime day;
  const _AddEventRow(this.day);

  @override
  Widget build(BuildContext context) => TextButton.icon(
    key: const Key('AddEventButton'),
    onPressed: () => showDialog<void>(
      context: context,
      builder: (_) => NewSectionDialog(
        timestamp: dateTimeToSimpleTimestamp(day, false, true),
      ),
    ),
    icon: const Icon(Icons.add),
    label: Text(context.l10n.add_event),
  );
}

class _Header extends StatelessWidget {
  final DateTime focusedDay;
  final CalendarFormat format;

  const _Header({required this.focusedDay, required this.format});

  static const _formats = [
    CalendarFormat.month,
    CalendarFormat.twoWeeks,
    CalendarFormat.week,
  ];

  DateTime _step(int direction) => switch (format) {
    CalendarFormat.month => DateTime(
      focusedDay.year,
      focusedDay.month + direction,
    ),
    CalendarFormat.twoWeeks => focusedDay.add(Duration(days: 14 * direction)),
    CalendarFormat.week => focusedDay.add(Duration(days: 7 * direction)),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final cubit = context.read<CalendarCubit>();
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                key: const Key('CalendarTitle'),
                onPressed: () => cubit.selectDate(DateTime.now()),
                style: TextButton.styleFrom(
                  foregroundColor: colors.onSurface,
                  textStyle: theme.textTheme.headlineSmall!.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                child: Text(DateFormat.yMMMM().format(focusedDay)),
              ),
            ),
          ),
          OutlinedButton(
            key: const Key('CalendarFormatButton'),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.onSurface,
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            onPressed: () => cubit.changeFormat(
              _formats[(_formats.indexOf(format) + 1) % _formats.length],
            ),
            child: Text(switch (format) {
              CalendarFormat.month => l10n.calendar_month,
              CalendarFormat.twoWeeks => l10n.calendar_two_weeks,
              CalendarFormat.week => l10n.calendar_week,
            }),
          ),
          IconButton(
            key: const Key('CalendarPrevious'),
            tooltip: MaterialLocalizations.of(context).previousPageTooltip,
            onPressed: () => cubit.focusDate(_step(-1)),
            icon: Icon(Icons.chevron_left, size: 28, color: colors.onSurface),
          ),
          IconButton(
            key: const Key('CalendarNext'),
            tooltip: MaterialLocalizations.of(context).nextPageTooltip,
            onPressed: () => cubit.focusDate(_step(1)),
            icon: Icon(Icons.chevron_right, size: 28, color: colors.onSurface),
          ),
        ],
      ),
    );
  }
}
