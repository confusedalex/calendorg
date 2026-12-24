import 'package:calendorg/core/files/cubit/org_files_cubit.dart';
import 'package:calendorg/core/files/services/org_files_repository.dart';
import 'package:calendorg/core/tag_colors/tag_color.dart';
import 'package:calendorg/core/settings/app_settings.dart';
import 'package:calendorg/core/settings/settings_cubit.dart';
import 'package:calendorg/entities/occurrence/occurrence.dart';
import 'package:calendorg/entities/occurrence/occurrence_generator.dart';
import 'package:calendorg/entities/org_entry/entry_edit.dart';
import 'package:calendorg/entities/org_entry/org_entry.dart';
import 'package:calendorg/entities/todo_states/todo_states_ignored.dart';
import 'package:calendorg/features/calendar/ui/event_card.dart';
import 'package:calendorg/features/event_view/ui/event_view.dart';
import 'package:file_picker_writable/file_picker_writable.dart';
import 'package:calendorg/l10n/calendorg_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/preferences.dart';

import '../../../helpers/entries.dart';

void main() {
  const markup = '''
* Heading 1
** orgmode meetup :meetups:
<2025-05-05>
<2025-05-06 11:00>
<2025-05-08 11:00-13:00>
<2025-05-28> <2025-05-15>
<2025-05-01>--<2025-05-03>
** School :school:
<2025-05-27>
''';
  final entry = parseEntries(markup).first;
  final occurrence = occurrencesFor(
    entry,
    DateTimeRange(start: DateTime(2025, 5), end: DateTime(2025, 5, 30)),
  ).first;
  const meetupTagColor = TagColor('meetups', Colors.pink);

  Future<void> initWidget(
    dynamic tester, {
    List<BlocProvider<dynamic>>? extraProviders,
    OrgFilesCubit? customOrgFilesCubit,
    Occurrence? shown,
  }) async {
    final settingsCubit = SettingsCubit(
      inMemoryPreferences(),
      const AppSettings(tagColors: [meetupTagColor]),
    );
    final orgFilesCubit = customOrgFilesCubit ?? FakeOrgFilesCubit();

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: settingsCubit),
          BlocProvider.value(value: orgFilesCubit),
          ...?extraProviders,
        ],
        child: MaterialApp(
          localizationsDelegates: CalendorgLocalizations.localizationsDelegates,
          supportedLocales: CalendorgLocalizations.supportedLocales,
          home: Scaffold(body: EventCard(shown ?? occurrence)),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('EventCard', () {
    group('EventCard displays correct information', () {
      testWidgets('EventCard display correct title', (tester) async {
        await initWidget(tester);

        expect(find.text(entry.title, findRichText: true), findsOneWidget);
      });
      testWidgets('EventCard displays correct TagColor', (tester) async {
        await initWidget(tester);

        final dot = tester.widget<DecoratedBox>(
          find.byKey(const Key('EventTagDot')),
        );

        expect(
          (dot.decoration as BoxDecoration).color,
          isSameColorAs(meetupTagColor.color),
        );
      });
      testWidgets('EventCard shows a date range as readable text', (
        tester,
      ) async {
        await initWidget(tester);

        expect(find.text('all day'), findsOneWidget);
        expect(
          find.text('day 1 of 3  ·  meetups', findRichText: true),
          findsOneWidget,
        );
        expect(find.text(occurrence.timestamp.toMarkup()), findsNothing);
      });
    });
    testWidgets('swiping a TODO marks it done', (tester) async {
      final task = parseEntries('* TODO Call mom\n<2025-05-05>\n').first;
      final cubit = FakeOrgFilesCubit();
      await initWidget(
        tester,
        customOrgFilesCubit: cubit,
        shown: Occurrence(
          entry: task,
          date: DateTime(2025, 5, 5),
          kind: OccurrenceKind.timestamp,
          timestamp: task.timestamps.first,
        ),
      );

      await tester.drag(find.byType(EventCard), const Offset(400, 0));
      await tester.pumpAndSettle();

      expect(cubit.edits.single.newState, (keyword: 'DONE'));
      expect(find.byType(EventCard), findsOneWidget);
    });

    testWidgets('a heading without a keyword cannot be swiped', (tester) async {
      await initWidget(tester);

      expect(find.byType(Dismissible), findsNothing);
    });

    testWidgets('EventCard tap will open EventView', (tester) async {
      await initWidget(tester);

      await tester.tap(find.byType(EventCard));
      await tester.pumpAndSettle();

      expect(find.byType(EventView), findsOneWidget);
    });
  });
}

class MockFileInfo extends Mock implements FileInfo {}

class MockOrgFilesRepository extends Mock implements OrgFilesRepository {}

class FakeOrgFilesCubit extends OrgFilesCubit {
  final edits = <EntryEdit>[];

  @override
  Future<void> applyEdit(OrgEntry entry, EntryEdit edit) async =>
      edits.add(edit);

  FakeOrgFilesCubit() : super(MockOrgFilesRepository()) {
    emit(
      OrgFilesState(
        directory: null,
        status: OrgFilesStatus.success,
        filePaths: {},
        todoStates: const OrgTodoStatesWithIgnored(
          todo: ['TODO'],
          done: ['DONE'],
          ignored: [],
        ),
        entries: [],
      ),
    );
  }
}
