import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';

/// Parses boundary input into a [ContinueWorkshopCommand].
ContinueWorkshopCommand parseContinueWorkshopCommand(Map<String, Object?> input) {
  final rawSessionId = input['sessionId'];
  if (rawSessionId is! String) throw const FormatException('Missing sessionId');
  return ContinueWorkshopCommand(sessionId: SessionId(rawSessionId));
}
