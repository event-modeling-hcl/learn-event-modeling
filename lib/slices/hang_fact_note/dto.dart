import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';

HangFactNoteCommand parseHangFactNoteCommand(Map<String, Object?> input) {
  // Assumption: DTO keys use camelCase matching workshop serialization (no explicit field_source in HCL).
  final rawFactName = input['factName'] as String?;
  return HangFactNoteCommand(
    sessionId: SessionId(input['sessionId'] as String),
    factName: rawFactName == null ? null : FactName(rawFactName),
    place: Place(input['place'] as int),
  );
}
