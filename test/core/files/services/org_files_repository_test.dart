import 'dart:io';

import 'package:calendorg/core/files/services/org_file_persistence_service.dart';
import 'package:calendorg/core/files/services/org_files_repository.dart';
import 'package:calendorg/entities/todo_states/todo_states_ignored.dart';
import 'package:calendorg/shared/org_text_hash.dart';
import 'package:file_picker_writable/file_picker_writable.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/entries.dart';

class MockFilePickerWritable extends Mock implements FilePickerWritable {}

class MockOrgFilePersistenceService extends Mock
    implements OrgFilePersistenceService {}

void main() {
  const markup = '* Exam\n<2026-05-01>\n';
  final fileInfo = FileInfo(
    identifier: 'test-identifier',
    persistable: false,
    uri: 'file:///test.org',
    fileName: 'test.org',
  );
  final dirInfo = DirectoryInfo(
    identifier: 'dir-identifier',
    persistable: false,
    uri: 'file:///',
  );

  late MockFilePickerWritable filePicker;
  late OrgFilesRepository repository;
  var source = markup;

  setUpAll(() {
    registerFallbackValue((FileInfo _, File _) => Future.value(''));
  });

  setUp(() {
    source = markup;
    filePicker = MockFilePickerWritable();
    repository = OrgFilesRepository(
      filePicker: filePicker,
      persistence: MockOrgFilePersistenceService(),
    );

    when(
      () => filePicker.resolveRelativePath(
        directoryIdentifier: dirInfo.identifier,
        relativePath: fileInfo.fileName!,
      ),
    ).thenAnswer((_) async => fileInfo);
    when(
      () => filePicker.readFile<String>(
        identifier: fileInfo.identifier,
        reader: any(named: 'reader'),
      ),
    ).thenAnswer((_) async => source);
  });

  group('parseEntriesForFiles', () {
    test('reuses the cached entries when the file hash matches', () async {
      final cached = parseEntries(markup, fileHash: orgTextHash(markup));

      final entries = await repository.parseEntriesForFiles(
        dirInfo,
        [fileInfo],
        [],
        cached,
      );

      expect(identical(entries.first, cached.first), isTrue);
    });

    test('parses the file when the cached hash is stale', () async {
      final cached = parseEntries(markup, fileHash: 'stale');

      final entries = await repository.parseEntriesForFiles(
        dirInfo,
        [fileInfo],
        [],
        cached,
      );

      expect(identical(entries.first, cached.first), isFalse);
      expect(entries.first.fileHash, orgTextHash(markup));
    });

    test('parses the file when nothing is cached', () async {
      final entries = await repository.parseEntriesForFiles(dirInfo, [
        fileInfo,
      ], []);

      expect(entries.single.title, 'Exam');
      expect(entries.single.filePath, 'test.org');
    });

    test('recognizes the current todo states', () async {
      source = '* NEXT Call\n* SOMEDAY Read\n<2026-05-01>\n';
      repository.todoStates = const OrgTodoStatesWithIgnored(
        todo: ['NEXT'],
        done: ['DONE'],
        ignored: ['SOMEDAY'],
      );

      final entries = await repository.parseEntriesForFiles(
        dirInfo,
        [fileInfo],
        ['SOMEDAY'],
      );

      expect(entries.map((e) => (e.todoKeyword, e.title)), [('NEXT', 'Call')]);
    });

    test('returns nothing when the directory is unknown', () async {
      final entries = await repository.parseEntriesForFiles(null, [
        fileInfo,
      ], []);

      expect(entries, isEmpty);
    });
  });
}
