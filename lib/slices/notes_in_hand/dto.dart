import '../../bounded_contexts/workshop/api.dart';
import 'query.dart';
import 'state.dart';

// Assumption: UI/API callers pass `'sessionId'` as a non-empty String.
NotesInHandQuery parseNotesInHandQuery(Map<String, Object?> input) {
  final raw = input['sessionId'];
  if (raw is! String) {
    throw ArgumentError.value(raw, 'sessionId', 'Expected String');
  }
  return SessionId(raw);
}

Map<String, Object?> encodeNotesInHandDto(NotesInHandState state) => {
  'notes': [for (final note in state.notes) note.value],
};
