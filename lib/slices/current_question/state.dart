import '../../bounded_contexts/workshop/api.dart';

bool sameList<T>(List<T> a, List<T> b) =>
    a.length == b.length && Iterable.generate(a.length, (i) => a[i] == b[i]).every((e) => e);

/// Projected read-model state for `current_question`.
final class CurrentQuestionState {
  const CurrentQuestionState({
    this.questionId,
    this.struckOptions = const [],
    this.reviewIntro,
    this.mistakeTopics = const [],
    this.reviewQueue = const [],
    this.reviewIndex = 0,
  });

  final QuestionId? questionId;
  final List<Option> struckOptions;
  final String? reviewIntro;
  final List<String> mistakeTopics;
  final List<String> reviewQueue;
  final int reviewIndex;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CurrentQuestionState &&
          questionId == other.questionId &&
          reviewIntro == other.reviewIntro &&
          sameList(struckOptions, other.struckOptions);

  @override
  int get hashCode => Object.hash(questionId, Object.hashAll(struckOptions), reviewIntro);

  @override
  String toString() => 'CurrentQuestionState($questionId, $struckOptions, $reviewIntro)';
}
