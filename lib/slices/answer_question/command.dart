import '../../bounded_contexts/workshop/api.dart';

final class AnswerQuestionCommand {
  const AnswerQuestionCommand({required this.sessionId, required this.questionId, required this.option});
  final SessionId sessionId;
  final QuestionId questionId;
  final Option option;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnswerQuestionCommand &&
          sessionId == other.sessionId &&
          questionId == other.questionId &&
          option == other.option;
  @override
  int get hashCode => Object.hash(sessionId, questionId, option);
}
