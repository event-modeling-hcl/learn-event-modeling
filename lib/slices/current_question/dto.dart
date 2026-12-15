import '../../bounded_contexts/workshop/api.dart';
import 'query.dart';
import 'state.dart';

CurrentQuestionQuery parseCurrentQuestionQuery(Map<String, Object?> input) {
  final raw = input['sessionId'];
  if (raw is! String) throw ArgumentError.value(raw, 'sessionId', 'Expected String');
  return SessionId(raw);
}

final class CurrentQuestionDto {
  const CurrentQuestionDto({this.questionId, required this.struckOptions, this.reviewIntro});

  factory CurrentQuestionDto.fromState(CurrentQuestionState state) => CurrentQuestionDto(
    questionId: state.questionId?.value,
    struckOptions: [for (final o in state.struckOptions) o.value],
    reviewIntro: state.reviewIntro,
  );

  final String? questionId;
  final List<String> struckOptions;
  final String? reviewIntro;

  Map<String, Object?> toJson() => {
    'questionId': questionId,
    'struckOptions': struckOptions,
    'reviewIntro': reviewIntro,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CurrentQuestionDto &&
          questionId == other.questionId &&
          reviewIntro == other.reviewIntro &&
          sameList(struckOptions, other.struckOptions);

  @override
  int get hashCode => Object.hash(questionId, Object.hashAll(struckOptions), reviewIntro);
}
