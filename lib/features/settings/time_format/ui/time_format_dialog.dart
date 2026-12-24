import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/settings/app_settings.dart';
import '../../../../core/settings/settings_cubit.dart';
import '../../../../l10n/calendorg_localizations.dart';
import '../../../../shared/ui/editor_dialog_shell.dart';
import '../../../../util.dart';

String timeFormatLabel(CalendorgLocalizations l10n, TimeFormat format) =>
    switch (format) {
      TimeFormat.system => l10n.time_format_system,
      TimeFormat.twelveHour => l10n.time_format_12,
      TimeFormat.twentyFourHour => l10n.time_format_24,
    };

class TimeFormatDialog extends StatelessWidget {
  const TimeFormatDialog({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocSelector<SettingsCubit, AppSettings, TimeFormat>(
        selector: (settings) => settings.timeFormat,
        builder: (context, format) => DialogShell(
          title: context.l10n.time_format,
          showClose: true,
          content: RadioGroup<TimeFormat>(
            groupValue: format,
            onChanged: (value) =>
                context.read<SettingsCubit>().setTimeFormat(value!),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final choice in TimeFormat.values)
                  RadioListTile<TimeFormat>(
                    contentPadding: EdgeInsets.zero,
                    title: Text(timeFormatLabel(context.l10n, choice)),
                    value: choice,
                  ),
              ],
            ),
          ),
        ),
      );
}
