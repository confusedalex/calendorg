import 'package:calendorg/core/files/cubit/org_files_cubit.dart';
import 'package:calendorg/core/files/services/org_files_repository.dart';
import 'package:calendorg/core/settings/app_settings.dart';
import 'package:calendorg/core/settings/settings_cubit.dart';
import 'package:calendorg/entities/org_entry/org_entry.dart';
import 'package:calendorg/entities/todo_states/todo_states_ignored.dart';
import 'package:calendorg/features/habits/ui/habits_page.dart';
import 'package:calendorg/l10n/calendorg_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/entries.dart';
import '../../../helpers/preferences.dart';

class MockOrgFilesRepository extends Mock implements OrgFilesRepository {}

class FakeOrgFilesCubit extends OrgFilesCubit {
  FakeOrgFilesCubit(List<OrgEntry> entries, {OrgFilesStatus? status})
    : super(MockOrgFilesRepository()) {
    emit(
      OrgFilesState(
        directory: null,
        status: status ?? OrgFilesStatus.success,
        filePaths: {},
        todoStates: OrgTodoStatesWithIgnored.defaults,
        entries: entries,
      ),
    );
  }

  final markedDone = <OrgEntry>[];

  @override
  Future<void> markHabitDone(OrgEntry entry) async => markedDone.add(entry);
}

const habits = '''
* TODO Stretch
SCHEDULED: <2026-12-26 Sat .+2d/4d>
:PROPERTIES:
:STYLE:    habit
:END:
:LOGBOOK:
- State "DONE"       from "TODO"       [2026-12-22 Tue 08:00]
:END:
* TODO Run
SCHEDULED: <2026-12-20 Sun .+1d>
:PROPERTIES:
:STYLE:    habit
:END:
* TODO Dentist
SCHEDULED: <2026-12-20 Sun>
''';

void main() {
  Future<FakeOrgFilesCubit> pumpPage(
    WidgetTester tester,
    String markup, {
    OrgFilesStatus? status,
  }) async {
    final cubit = FakeOrgFilesCubit(parseEntries(markup), status: status);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<OrgFilesCubit>.value(value: cubit),
          BlocProvider(
            create: (_) =>
                SettingsCubit(inMemoryPreferences(), const AppSettings()),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: CalendorgLocalizations.localizationsDelegates,
          supportedLocales: CalendorgLocalizations.supportedLocales,
          home: Scaffold(body: HabitsPage(today: DateTime(2026, 12, 24))),
        ),
      ),
    );
    return cubit;
  }

  testWidgets('shows a hint without habits', (tester) async {
    await pumpPage(tester, '* TODO Dentist\nSCHEDULED: <2026-12-20 Sun>\n');

    expect(find.textContaining('No habits yet'), findsOne);
    expect(find.byKey(const Key('MarkHabitDone')), findsNothing);
  });

  testWidgets('lists only habits, the most urgent first', (tester) async {
    await pumpPage(tester, habits);

    final titles = tester
        .widgetList<RichText>(find.byType(RichText))
        .map((text) => text.text.toPlainText())
        .where((text) => text.startsWith('TODO '))
        .toList();

    expect(titles, ['TODO Run', 'TODO Stretch']);
    expect(find.textContaining('Dentist'), findsNothing);
  });

  testWidgets('shows the schedule and a 28 day graph', (tester) async {
    await pumpPage(tester, habits);

    expect(find.text('Sat, Dec 26  ·  every 2 to 4 days'), findsOne);
    expect(find.text('Sun, Dec 20  ·  daily'), findsOne);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget.key is ValueKey<String> &&
            (widget.key! as ValueKey<String>).value.startsWith('habit-day-'),
      ),
      findsNWidgets(56),
    );
    expect(find.byIcon(Icons.check), findsNWidgets(3));
  });

  testWidgets('the button marks the habit done', (tester) async {
    final cubit = await pumpPage(tester, habits);

    await tester.tap(find.byKey(const Key('MarkHabitDone')).first);

    expect(cubit.markedDone.single.title, 'Run');
  });

  testWidgets('the button is disabled while files load', (tester) async {
    final cubit = await pumpPage(
      tester,
      habits,
      status: OrgFilesStatus.loading,
    );

    await tester.tap(find.byKey(const Key('MarkHabitDone')).first);

    expect(cubit.markedDone, isEmpty);
  });
}
