import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';

// Assumption: caller provides the active sessionId in the boundary input map.
RestartWorkshopCommand parseRestartWorkshopCommand(Map<String, Object?> input) {
  final raw = input['sessionId'];
  if (raw is! String) throw const FormatException('Missing or invalid sessionId');
  return RestartWorkshopCommand(sessionId: SessionId(raw));
}
