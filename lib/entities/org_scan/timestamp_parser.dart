import 'package:org_parser/org_parser.dart';
import 'package:petitparser/petitparser.dart';

final definition = OrgContentParserDefinition();
final parser = definition.buildFrom(definition.timestamp()).end();

OrgTimestamp parseActiveTimestamp(String markup) {
  return parser.parse(markup).value;
}
