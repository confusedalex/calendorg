import 'package:calendorg/core/files/cubit/org_files_cubit.dart';
import 'package:calendorg/core/tag_colors/tag_color.dart';
import 'package:calendorg/core/settings/app_settings.dart';
import 'package:calendorg/core/settings/settings_cubit.dart';
import 'package:calendorg/entities/todo_states/todo_states_ignored.dart';
import 'package:calendorg/features/calendar/model/calendar_cubit.dart';
import 'package:calendorg/features/calendar/ui/calendar_view.dart';
import 'package:calendorg/features/calendar/ui/event_card.dart';
import 'package:calendorg/features/new_section/ui/new_section_dialog.dart';
import 'package:file_picker_writable/file_picker_writable.dart';
import 'package:calendorg/l10n/calendorg_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../helpers/preferences.dart';

import '../../../helpers/entries.dart';

void main() {
  group('CalendarWidget', () {
    const markup = '''
* Heading 1
** orgmode meetup
<2025-05-05>
<2025-05-05>
<2025-05-06 11:00>
<2025-05-01>--<2025-05-03>
** School :school:
<2025-05-27>
<2025-05-27>
<2025-05-05>
<2025-05-08 11:00-13:00>
* Home :@home:
<2025-05-08 11:00-13:00>
<2025-05-08 11:00-13:00>
<2025-05-28> <2025-05-15>
''';

    const schoolTagColor = TagColor('school', Colors.orange);
    const homeTagColor = TagColor('@home', Colors.lightGreen);
    const workTagColor = TagColor('@work', Colors.yellow);
    late OrgFilesCubit orgFilesCubit;
    late CalendarCubit calendarCubit;

    orgFilesCubit = MockOrgFilesBloc(markup);

    setUp(() {
      calendarCubit = CalendarCubit(DateTime(2025, 05, 17), orgFilesCubit);
    });

    Future<void> pumpWidgetToTester(dynamic tester) async {
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: orgFilesCubit),
            BlocProvider.value(value: calendarCubit),
            BlocProvider(
              create: (context) => SettingsCubit(
                inMemoryPreferences(),
                const AppSettings(
                  tagColors: [schoolTagColor, homeTagColor, workTagColor],
                ),
              ),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates:
                CalendorgLocalizations.localizationsDelegates,
            supportedLocales: CalendorgLocalizations.supportedLocales,
            home: Scaffold(body: CalendarView()),
          ),
        ),
      );
    }

    testWidgets('Calendar should show marker for every tag occurrence at day', (
      tester,
    ) async {
      await pumpWidgetToTester(tester);

      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CircleAvatar), findsNWidgets(11));
    });

    testWidgets('Calendar respects tag colors from model', (tester) async {
      await pumpWidgetToTester(tester);

      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1)),
      );
      await tester.pumpAndSettle();

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is CircleAvatar && widget.backgroundColor == Colors.orange,
        ),
        findsNWidgets(3),
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is CircleAvatar && widget.backgroundColor == untaggedColor,
        ),
        findsNWidgets(5),
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is CircleAvatar &&
              widget.backgroundColor == Colors.lightGreen,
        ),
        findsNWidgets(3),
      );

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is CircleAvatar && widget.backgroundColor == Colors.green,
        ),
        findsNothing,
      );
    });

    testWidgets('Date will change', (tester) async {
      await pumpWidgetToTester(tester);

      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1)),
      );
      await tester.pumpAndSettle();

      expect(
        isSameDay(calendarCubit.state.focusedDay, DateTime(2025, 05, 17)),
        isTrue,
      );
      await tester.tap(find.byKey(const Key('CellContent-2025-5-16')));
      expect(
        isSameDay(calendarCubit.state.focusedDay, DateTime(2025, 05, 16)),
        isTrue,
      );
    });
    testWidgets('Changing calendar format works', (tester) async {
      await pumpWidgetToTester(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('CalendarFormatButton')));

      expect(
        calendarCubit.state.calendarFormat,
        equals(CalendarFormat.twoWeeks),
      );
    });
    testWidgets('Swiping the day list moves a day', (tester) async {
      await pumpWidgetToTester(tester);
      await tester.pumpAndSettle();

      await tester.fling(
        find.byKey(const Key('DayList')),
        const Offset(-300, 0),
        1000,
      );
      await tester.pumpAndSettle();
      expect(calendarCubit.state.selectedDate, DateTime(2025, 5, 18));

      await tester.fling(
        find.byKey(const Key('DayList')),
        const Offset(300, 0),
        1000,
      );
      await tester.pumpAndSettle();
      await tester.fling(
        find.byKey(const Key('DayList')),
        const Offset(300, 0),
        1000,
      );
      await tester.pumpAndSettle();
      expect(calendarCubit.state.selectedDate, DateTime(2025, 5, 16));
    });

    testWidgets('The arrows move a month', (tester) async {
      await pumpWidgetToTester(tester);
      await tester.pumpAndSettle();
      expect(find.text('May 2025'), findsOneWidget);

      await tester.tap(find.byKey(const Key('CalendarNext')));
      await tester.pumpAndSettle();
      expect(calendarCubit.state.focusedDay.month, 6);
      expect(find.text('June 2025'), findsOneWidget);

      await tester.tap(find.byKey(const Key('CalendarPrevious')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('CalendarPrevious')));
      await tester.pumpAndSettle();
      expect(calendarCubit.state.focusedDay.month, 4);
    });
    testWidgets(
      'CalendarView shows eventCards for every event, when events are there',
      (tester) async {
        calendarCubit = CalendarCubit(DateTime(2025, 05, 05), orgFilesCubit);

        await pumpWidgetToTester(tester);
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 1)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(EventCard), findsNWidgets(3));
      },
    );
    testWidgets('CalendarView shows no eventCards, when no events are there', (
      tester,
    ) async {
      await pumpWidgetToTester(tester);
      await tester.pumpAndSettle();

      expect(find.byType(EventCard), findsNothing);
    });

    testWidgets('the add row on a day with events opens the dialog', (
      tester,
    ) async {
      calendarCubit = CalendarCubit(DateTime(2025, 05, 05), orgFilesCubit);
      await pumpWidgetToTester(tester);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1)),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const Key('AddEventButton')),
        100,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('DayList')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(find.byKey(const Key('AddEventButton')));
      await tester.pumpAndSettle();

      expect(find.byType(NewSectionDialog), findsOneWidget);
    });

    testWidgets('the add row on an empty day opens the dialog', (tester) async {
      await pumpWidgetToTester(tester);
      await tester.pumpAndSettle();

      expect(find.byType(NewSectionDialog), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);

      await tester.tap(find.byKey(const Key('AddEventButton')));
      await tester.pumpAndSettle();

      expect(find.byType(NewSectionDialog), findsOneWidget);
    });
  });
}

class MockOrgFilesBloc extends Mock implements OrgFilesCubit {
  final fileInfo = MockFileInfo();
  final String markup;

  MockOrgFilesBloc(this.markup);

  @override
  OrgFilesState get state => OrgFilesState(
    directory: null,
    status: OrgFilesStatus.success,
    filePaths: {fileInfo},
    todoStates: const OrgTodoStatesWithIgnored(
      todo: ['TODO'],
      done: ['DONE'],
      ignored: [],
    ),
    entries: parseEntries(markup),
  );

  @override
  Stream<OrgFilesState> get stream => Stream.value(state);
}

class MockFileInfo extends Mock implements FileInfo {}
