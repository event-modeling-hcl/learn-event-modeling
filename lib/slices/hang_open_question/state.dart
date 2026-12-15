import '../../bounded_contexts/workshop/api.dart';

final class HangOpenQuestionState {
  const HangOpenQuestionState({this.lifecycle});

  final SessionLifecycleState? lifecycle;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is HangOpenQuestionState && lifecycle == other.lifecycle;

  @override
  int get hashCode => lifecycle.hashCode;
}
