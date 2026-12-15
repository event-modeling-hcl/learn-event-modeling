import '../../bounded_contexts/workshop/api.dart';

sealed class AnswerQuestionError implements Exception {
  const AnswerQuestionError(this.message);
  final String message;
  @override
  String toString() => '$runtimeType: $message';
}

final class OptionAlreadyStruckError extends AnswerQuestionError {
  const OptionAlreadyStruckError(this.questionId, this.option) : super('Option is already struck.');
  final QuestionId questionId;
  final Option option;
}

final class UnknownQuestionOptionError extends AnswerQuestionError {
  const UnknownQuestionOptionError(this.questionId, this.option) : super('Unknown question or option.');
  final QuestionId questionId;
  final Option option;
}
