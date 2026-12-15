import '../../bounded_contexts/workshop/api.dart';

final class HangFactNoteState {
  const HangFactNoteState({this.lifecycle});

  final SessionLifecycleState? lifecycle;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is HangFactNoteState && lifecycle == other.lifecycle;

  @override
  int get hashCode => Object.hash(HangFactNoteState, lifecycle);
}
