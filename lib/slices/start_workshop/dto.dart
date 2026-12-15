import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';

// Assumption: UI/API callers pass `'sessionId'` as a non-empty String (generated client-side or by caller).
StartWorkshopCommand parseStartWorkshopCommand(Map<String, Object?> input) {
  final raw = input['sessionId'];
  if (raw is! String) {
    throw ArgumentError.value(raw, 'sessionId', 'Expected String');
  }
  return StartWorkshopCommand(sessionId: SessionId(raw));
}
