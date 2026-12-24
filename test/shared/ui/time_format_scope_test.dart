import 'package:calendorg/core/settings/app_settings.dart';
import 'package:calendorg/core/settings/settings_cubit.dart';
import 'package:calendorg/shared/ui/time_format_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/preferences.dart';

void main() {
  Future<String> formatted(WidgetTester tester, TimeFormat format) async {
    late String text;
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => SettingsCubit(
          inMemoryPreferences(),
          AppSettings(timeFormat: format),
        ),
        child: MaterialApp(
          builder: (_, child) => TimeFormatScope(child: child!),
          home: Builder(
            builder: (context) {
              text = MaterialLocalizations.of(context).formatTimeOfDay(
                const TimeOfDay(hour: 13, minute: 30),
                alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(
                  context,
                ),
              );
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    return text;
  }

  testWidgets('forces 24-hour time', (tester) async {
    expect(await formatted(tester, TimeFormat.twentyFourHour), '13:30');
  });

  testWidgets('forces 12-hour time', (tester) async {
    expect(await formatted(tester, TimeFormat.twelveHour), '1:30 PM');
  });
}
