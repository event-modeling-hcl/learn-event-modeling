import '../../bounded_contexts/workshop/api.dart';

final class AnswerQuestionState {
  const AnswerQuestionState({this.struckOptions = const {}});
  final Set<(String, String)> struckOptions;
  bool isStruck(QuestionId q, Option o) => struckOptions.contains((q.value, o.value));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnswerQuestionState &&
          struckOptions.length == other.struckOptions.length &&
          struckOptions.every(other.struckOptions.contains);
  @override
  int get hashCode => Object.hashAllUnordered(struckOptions);
}
