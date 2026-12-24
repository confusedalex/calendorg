import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/settings/app_settings.dart';
import '../../../../core/settings/settings_cubit.dart';
import '../../../../l10n/calendorg_localizations.dart';
import '../../../../shared/ui/editor_dialog_shell.dart';
import '../../../../util.dart';

String deadlineWarningLabel(CalendorgLocalizations l10n, int days) =>
    days == 0 ? l10n.deadline_warning_off : l10n.deadline_warning_days(days);

class DeadlineWarningDialog extends StatelessWidget {
  const DeadlineWarningDialog({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocSelector<SettingsCubit, AppSettings, int>(
        selector: (settings) => settings.deadlineWarningDays,
        builder: (context, days) {
          final l10n = context.l10n;
          final theme = Theme.of(context);
          return DialogShell(
            title: l10n.deadline_warnings,
            showClose: true,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.deadline_warnings_hint,
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                RadioGroup<int>(
                  groupValue: days,
                  onChanged: (value) => context
                      .read<SettingsCubit>()
                      .setDeadlineWarningDays(value!),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final choice in {...deadlineWarningChoices, days})
                        RadioListTile<int>(
                          key: Key('DeadlineWarning$choice'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(deadlineWarningLabel(l10n, choice)),
                          value: choice,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
}
