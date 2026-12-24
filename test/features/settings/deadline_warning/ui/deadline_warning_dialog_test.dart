import 'package:calendorg/core/settings/app_settings.dart';
import 'package:calendorg/core/settings/settings_cubit.dart';
import 'package:calendorg/features/settings/deadline_warning/ui/deadline_warning_dialog.dart';
import 'package:calendorg/l10n/calendorg_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/preferences.dart';

void main() {
  late SettingsCubit cubit;

  Future<void> pumpDialog(WidgetTester tester, AppSettings settings) async {
    cubit = SettingsCubit(inMemoryPreferences(), settings);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: CalendorgLocalizations.localizationsDelegates,
        supportedLocales: CalendorgLocalizations.supportedLocales,
        home: BlocProvider.value(
          value: cubit,
          child: const Scaffold(body: DeadlineWarningDialog()),
        ),
      ),
    );
  }

  testWidgets('offers off and a few day counts', (tester) async {
    await pumpDialog(tester, const AppSettings());

    expect(find.text('Off'), findsOne);
    expect(find.text('3 days ahead'), findsOne);
    expect(find.text('14 days ahead'), findsOne);
    expect(find.text('30 days ahead'), findsOne);
  });

  testWidgets('picking a choice saves it', (tester) async {
    await pumpDialog(tester, const AppSettings());

    await tester.tap(find.text('Off'));
    await tester.pump();

    expect(cubit.state.deadlineWarningDays, 0);
  });

  testWidgets('keeps a custom value selectable', (tester) async {
    await pumpDialog(tester, const AppSettings(deadlineWarningDays: 5));

    expect(find.text('5 days ahead'), findsOne);
  });
}
