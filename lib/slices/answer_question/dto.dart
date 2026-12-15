import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';

// Assumption: sessionId is supplied on the request payload because answer_question acts on an existing session.
AnswerQuestionCommand parseAnswerQuestionCommand(Map<String, Object?> input) {
  final (s, q, o) = (input['sessionId'], input['questionId'], input['option']);
  if (s is! String || s.isEmpty || q is! String || o is! String) {
    throw const FormatException('Missing or invalid sessionId, questionId, or option.');
  }
  return AnswerQuestionCommand(sessionId: SessionId(s), questionId: QuestionId(q), option: Option(o));
}
