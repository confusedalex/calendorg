import 'package:calendorg/core/files/cubit/org_files_cubit.dart';
import 'package:calendorg/core/files/services/org_files_repository.dart';
import 'package:calendorg/core/settings/app_settings.dart';
import 'package:calendorg/core/settings/settings_cubit.dart';
import 'package:calendorg/entities/org_entry/org_entry.dart';
import 'package:calendorg/entities/todo_states/todo_states_ignored.dart';
import 'package:calendorg/features/settings/agenda_files/ui/agenda_page.dart';
import 'package:calendorg/features/today_page/ui/today_page.dart';
import 'package:calendorg/l10n/calendorg_localizations.dart';
import 'package:file_picker_writable/file_picker_writable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/entries.dart';
import '../../../helpers/preferences.dart';

class MockOrgFilesRepository extends Mock implements OrgFilesRepository {}

class FakeOrgFilesCubit extends OrgFilesCubit {
  FakeOrgFilesCubit(OrgFilesState state) : super(MockOrgFilesRepository()) {
    emit(state);
  }
}

OrgFilesState filesState({
  OrgFilesStatus status = OrgFilesStatus.success,
  DirectoryInfo? directory,
  Set<FileInfo> filePaths = const {},
  List<OrgEntry> entries = const [],
}) => OrgFilesState(
  directory: directory,
  status: status,
  filePaths: filePaths,
  todoStates: OrgTodoStatesWithIgnored.defaults,
  entries: entries,
);

String orgDate(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

void main() {
  Future<void> pumpTodayPage(
    WidgetTester tester,
    OrgFilesState state, {
    AppSettings settings = const AppSettings(),
  }) => tester.pumpWidget(
    RepositoryProvider<OrgFilesRepository>(
      create: (_) => MockOrgFilesRepository(),
      child: MultiBlocProvider(
        providers: [
          BlocProvider<OrgFilesCubit>(create: (_) => FakeOrgFilesCubit(state)),
          BlocProvider(
            create: (_) => SettingsCubit(inMemoryPreferences(), settings),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: CalendorgLocalizations.localizationsDelegates,
          supportedLocales: CalendorgLocalizations.supportedLocales,
          home: Scaffold(body: TodayPage()),
        ),
      ),
    ),
  );

  testWidgets('shows the setup hint without an org folder', (tester) async {
    await pumpTodayPage(tester, filesState());

    expect(find.text('Choose files'), findsOne);
  });

  testWidgets('the setup hint opens the file settings', (tester) async {
    await pumpTodayPage(tester, filesState());

    await tester.tap(find.text('Choose files'));
    await tester.pumpAndSettle();

    expect(find.byType(AgendaPage), findsOne);
  });

  testWidgets('shows no setup hint while loading', (tester) async {
    await pumpTodayPage(tester, filesState(status: OrgFilesStatus.loading));

    expect(find.text('Choose files'), findsNothing);
  });

  testWidgets('shows no setup hint when files are set', (tester) async {
    await pumpTodayPage(
      tester,
      filesState(
        directory: DirectoryInfo(
          identifier: 'org',
          persistable: true,
          uri: 'org-uri',
        ),
        filePaths: {
          FileInfo(
            identifier: 'work',
            persistable: true,
            uri: 'work-uri',
            fileName: 'work.org',
          ),
        },
      ),
    );

    expect(find.text('Choose files'), findsNothing);
    expect(find.text('Nothing planned for the next 3 days'), findsOne);
  });

  testWidgets('shows overdue tasks under today', (tester) async {
    final now = DateTime.now();
    final threeDaysAgo = orgDate(now.subtract(const Duration(days: 3)));
    final yesterday = orgDate(now.subtract(const Duration(days: 1)));
    final markup =
        '* TODO Pay rent\nDEADLINE: <$threeDaysAgo>\n'
        '* TODO Call mom\nSCHEDULED: <$yesterday>\n'
        '* DONE Old task\nSCHEDULED: <$yesterday>\n';

    await pumpTodayPage(
      tester,
      filesState(
        directory: DirectoryInfo(
          identifier: 'org',
          persistable: true,
          uri: 'org-uri',
        ),
        filePaths: {
          FileInfo(
            identifier: 'work',
            persistable: true,
            uri: 'work-uri',
            fileName: 'work.org',
          ),
        },
        entries: parseEntries(markup),
      ),
    );

    expect(find.text('Today'), findsOne);
    expect(find.textContaining('3 days overdue', findRichText: true), findsOne);
    expect(
      find.textContaining('scheduled yesterday', findRichText: true),
      findsOne,
    );
    expect(find.textContaining('Old task', findRichText: true), findsNothing);
  });

  testWidgets('hides done items when the setting is off', (tester) async {
    final today = orgDate(DateTime.now());
    final markup =
        '* TODO Open task\nSCHEDULED: <$today>\n'
        '* DONE Closed task\nSCHEDULED: <$today>\n';
    final state = filesState(
      directory: DirectoryInfo(
        identifier: 'org',
        persistable: true,
        uri: 'org-uri',
      ),
      filePaths: {
        FileInfo(
          identifier: 'work',
          persistable: true,
          uri: 'work-uri',
          fileName: 'work.org',
        ),
      },
      entries: parseEntries(markup),
    );

    await pumpTodayPage(
      tester,
      state,
      settings: const AppSettings(showDone: false),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Open task', findRichText: true), findsOne);
    expect(
      find.textContaining('Closed task', findRichText: true),
      findsNothing,
    );
  });

  testWidgets('shows due habits only under today', (tester) async {
    final now = DateTime.now();
    final yesterday = orgDate(now.subtract(const Duration(days: 1)));
    final tomorrow = orgDate(now.add(const Duration(days: 1)));
    final markup =
        '* TODO Run\nSCHEDULED: <$yesterday .+1d>\n'
        ':PROPERTIES:\n:STYLE: habit\n:END:\n'
        '* TODO Later\nSCHEDULED: <$tomorrow .+1d>\n'
        ':PROPERTIES:\n:STYLE: habit\n:END:\n';

    await pumpTodayPage(
      tester,
      filesState(
        directory: DirectoryInfo(
          identifier: 'org',
          persistable: true,
          uri: 'org-uri',
        ),
        filePaths: {
          FileInfo(
            identifier: 'work',
            persistable: true,
            uri: 'work-uri',
            fileName: 'work.org',
          ),
        },
        entries: parseEntries(markup),
      ),
    );

    expect(find.text('Today'), findsOne);
    expect(find.textContaining('Run', findRichText: true), findsOne);
    expect(find.textContaining('Later', findRichText: true), findsNothing);
  });
}
