import 'package:calendorg/entities/org_scan/timestamp_parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:org_parser/org_parser.dart';
import 'package:petitparser/petitparser.dart';

void main() {
  group('parseActiveTimestamp', () {
    test('date', () {
      final timestamp =
          parseActiveTimestamp('<2026-10-08 Thu>') as OrgSimpleTimestamp;
      expect(timestamp, isNotNull);
      expect(timestamp.prefix, '<');
      expect(timestamp.date.year, '2026');
      expect(timestamp.date.month, '10');
      expect(timestamp.date.day, '08');
      expect(timestamp.date.dayName, 'Thu');
      expect(timestamp.suffix, '>');
    });
    test('date with time', () {
      final timestamp =
          parseActiveTimestamp('<2026-10-08 Thu 15:50>') as OrgSimpleTimestamp;
      expect(timestamp, isNotNull);
      expect(timestamp.prefix, '<');
      expect(timestamp.date.year, '2026');
      expect(timestamp.date.month, '10');
      expect(timestamp.date.day, '08');
      expect(timestamp.time!.hour, '15');
      expect(timestamp.time!.minute, '50');
      expect(timestamp.date.dayName, 'Thu');
      expect(timestamp.suffix, '>');
    });
    test('date with time range', () {
      final timestamp =
          parseActiveTimestamp('<2026-10-08 Thu 15:50-17:00>')
              as OrgTimeRangeTimestamp;
      expect(timestamp, isNotNull);
      expect(timestamp.prefix, '<');
      expect(timestamp.date.year, '2026');
      expect(timestamp.date.month, '10');
      expect(timestamp.date.day, '08');
      expect(timestamp.timeStart.hour, '15');
      expect(timestamp.timeStart.minute, '50');
      expect(timestamp.timeEnd.hour, '17');
      expect(timestamp.timeEnd.minute, '00');
      expect(timestamp.date.dayName, 'Thu');
      expect(timestamp.suffix, '>');
    });
    test('date with date range', () {
      final timestamp =
          parseActiveTimestamp('<2026-10-08 Thu 08:15>--<2026-10-10 Sat 14:15>')
              as OrgDateRangeTimestamp;
      final start = timestamp.start as OrgSimpleTimestamp;
      expect(timestamp, isNotNull);
      expect(start.prefix, '<');
      expect(start.date.year, '2026');
      expect(start.date.month, '10');
      expect(start.date.day, '08');
      expect(start.time!.hour, '08');
      expect(start.time!.minute, '15');
      expect(start.date.dayName, 'Thu');
      expect(start.suffix, '>');
    });
  });

  group('tryParseTimestamp', () {
    final orgParser = () {
      final definition = OrgContentParserDefinition();
      return definition.buildFrom(definition.timestamp()).end();
    }();

    String? viaOrgParser(String markup) => switch (orgParser.parse(markup)) {
      Success(value: final OrgTimestamp timestamp) => _describe(timestamp),
      _ => null,
    };

    const samples = [
      '<2026-10-08>',
      '<2026-10-08 Thu>',
      '[2026-10-08 Thu]',
      '<2026-10-08 Thu 9:05>',
      '<2026-10-08 Thu 15:50>',
      '<2026-10-08 15:50>',
      '<2026-10-08   Thu   15:50  >',
      '<2026-10-08Thu>',
      '<2026-10-08 Do. 15:50>',
      '<2026-10-08 Thu 15:50-17:00>',
      '<2026-10-08 Thu 15:50-17:00 +1w>',
      '<2026-10-08 Thu +1w>',
      '<2026-10-08 Thu ++1m -3d>',
      '<2026-10-08 Thu .+2d/4d>',
      '<2026-10-08 Thu --2d>',
      '<2026-10-08 Thu +1w-2d>',
      '<2026-10-08 Thu 10:00-1d>',
      '<2026-10-08 Thu>--<2026-10-10 Sat>',
      '<2026-10-08 Thu 08:15>--<2026-10-10 Sat 14:15>',
      '<2026-10-08>-<2026-10-10>',
      '<2026-10-08>---<2026-10-10>',
      '[2026-10-08]--[2026-10-10]',
      '<2026-10-08 Thu 9:00-10:00>--<2026-10-09 Fri 11:00-12:00>',
      '<2026-10-08]',
      '<2026-10-08>--[2026-10-10]',
      '<2026-10-08>----<2026-10-10>',
      '<2026-10-08 Thu +1w +2w +3w>',
      '<2026-10-08 Thu 1050>',
      '<2026-10-08 Thu 10:5>',
      '<2026-1-08>',
      '<2026-10-08 Thu foo bar>',
      '<2026-10-08 Thu +1x>',
      '<%%(diary-float t 4 2)>',
      '2026-10-08',
      '',
    ];

    for (final markup in samples) {
      test('parses $markup like org_parser', () {
        final timestamp = tryParseTimestamp(markup);
        expect(
          timestamp == null ? null : _describe(timestamp),
          viaOrgParser(markup),
        );
      });
    }
  });
}

String _describe(OrgTimestamp timestamp) => switch (timestamp) {
  OrgSimpleTimestamp(:final prefix, :final date, :final time, :final suffix) =>
    'simple $prefix$date $time ${_modifiers(timestamp.modifiers)}$suffix',
  OrgTimeRangeTimestamp(
    :final prefix,
    :final date,
    :final timeStart,
    :final timeEnd,
    :final suffix,
  ) =>
    'time range $prefix$date $timeStart $timeEnd '
        '${_modifiers(timestamp.modifiers)}$suffix',
  OrgDateRangeTimestamp(:final start, :final delimiter, :final end) =>
    'date range ${_describe(start)} $delimiter ${_describe(end)}',
};

String _modifiers(Iterable<OrgTimestampModifier> modifiers) => [
  for (final m in modifiers) '${m.prefix}${m.value}${m.unit}${m.suffix}',
].join(',');
