import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';

HangOpenQuestionCommand parseHangOpenQuestionCommand(Map<String, Object?> input) {
  if (input case {'sessionId': final String sessionId, 'openQuestion': final String openQuestion}) {
    return HangOpenQuestionCommand(sessionId: SessionId(sessionId), openQuestion: OpenQuestion(openQuestion));
  }
  throw const FormatException('Expected String sessionId and openQuestion.');
}
