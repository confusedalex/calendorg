import 'package:calendorg/entities/org_scan/timestamp_parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:org_parser/org_parser.dart';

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
      expect(start, '<');
      expect(start.date.year, '2026');
      expect(start.date.month, '10');
      expect(start.date.day, '08');
      expect(start.time!.hour, '08');
      expect(start.time!.minute, '15');
      expect(start.date.dayName, 'Thu');
      expect(start.suffix, '>');
    });
  });
}
