import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../../core/files/cubit/org_files_cubit.dart';
import '../../../../core/logging.dart';
import '../../../../core/settings/settings_cubit.dart';
import '../../../../shared/ui/page_title.dart';
import '../../../../util.dart';
import '../../agenda_files/ui/agenda_page.dart';
import '../../deadline_warning/ui/deadline_warning_dialog.dart';
import '../../debug/ui/debug_page.dart';
import '../../starting_day/ui/starting_day_dialog.dart';
import '../../tags/ui/tags_page.dart';
import '../../theme/ui/theme_dialog.dart';
import '../../time_format/ui/time_format_dialog.dart';
import '../../todo_state/ui/todo_states_dialog.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.select((SettingsCubit cubit) => cubit.state);
    final directory = context.select(
      (OrgFilesCubit cubit) => cubit.state.directory?.fileName,
    );
    final todoStates = settings.todoStates;
    final chevron = Icon(
      Icons.chevron_right,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );

    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        PageTitle(l10n.nav_settings),
        _SectionHeader(l10n.settings_section_files),
        ListTile(
          title: Text(l10n.agenda_files),
          subtitle: Text(directory ?? l10n.not_set),
          trailing: chevron,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AgendaPage()),
          ),
        ),
        _SectionHeader(l10n.settings_section_agenda),
        ListTile(
          title: Text(l10n.deadline_warnings),
          subtitle: Text(
            deadlineWarningLabel(l10n, settings.deadlineWarningDays),
          ),
          onTap: () => showDialog(
            context: context,
            builder: (_) => const DeadlineWarningDialog(),
          ),
        ),
        SwitchListTile(
          key: const Key('ShowDoneSwitch'),
          title: Text(l10n.show_done),
          subtitle: Text(l10n.show_done_hint),
          value: settings.showDone,
          onChanged: (value) =>
              context.read<SettingsCubit>().setShowDone(showDone: value),
        ),
        ListTile(
          title: Text(l10n.todo_states),
          subtitle: Text(
            [...todoStates.todo, ...todoStates.done].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () => showDialog(
            context: context,
            builder: (_) => const TodoStatesDialog(),
          ),
        ),
        _SectionHeader(l10n.settings_section_calendar),
        ListTile(
          title: Text(l10n.tag_colors),
          subtitle: Text(
            settings.tagColors.isEmpty
                ? l10n.not_set
                : settings.tagColors.map((t) => t.tag).join(', '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: chevron,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TagsPage()),
          ),
        ),
        ListTile(
          title: Text(l10n.starting_day_of_week),
          subtitle: Text(
            settings.startingDay == StartingDayOfWeek.sunday
                ? l10n.sunday
                : l10n.monday,
          ),
          onTap: () => showDialog(
            context: context,
            builder: (_) => const StartingDateDialog(),
          ),
        ),
        _SectionHeader(l10n.settings_section_appearance),
        ListTile(
          title: Text(l10n.theme),
          subtitle: Text(switch (settings.themeMode) {
            ThemeMode.dark => l10n.theme_dark,
            ThemeMode.light => l10n.theme_light,
            ThemeMode.system => l10n.theme_automatic,
          }),
          onTap: () =>
              showDialog(context: context, builder: (_) => const ThemeDialog()),
        ),
        ListTile(
          title: Text(l10n.time_format),
          subtitle: Text(timeFormatLabel(l10n, settings.timeFormat)),
          onTap: () => showDialog(
            context: context,
            builder: (_) => const TimeFormatDialog(),
          ),
        ),
        _SectionHeader(l10n.settings_section_diagnostics),
        ListTile(
          title: Text(l10n.copy_log),
          onTap: () async {
            final messenger = ScaffoldMessenger.of(context);
            final message = l10n.log_copied;
            await Clipboard.setData(ClipboardData(text: logText));
            messenger.showSnackBar(SnackBar(content: Text(message)));
          },
        ),
        if (kDebugMode)
          ListTile(
            title: Text(l10n.debug),
            trailing: chevron,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DebugPage()),
            ),
          ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelMedium!.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
