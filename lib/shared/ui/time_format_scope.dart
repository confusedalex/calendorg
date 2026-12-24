import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/settings/app_settings.dart';
import '../../core/settings/settings_cubit.dart';

class TimeFormatScope extends StatelessWidget {
  final Widget child;
  const TimeFormatScope({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final timeFormat = context.select(
      (SettingsCubit cubit) => cubit.state.timeFormat,
    );
    if (timeFormat == TimeFormat.system) return child;

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        alwaysUse24HourFormat: timeFormat == TimeFormat.twentyFourHour,
      ),
      child: child,
    );
  }
}
