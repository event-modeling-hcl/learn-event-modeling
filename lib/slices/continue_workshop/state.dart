import '../../bounded_contexts/workshop/api.dart';

/// Decision state holding the current session lifecycle stage.
final class ContinueWorkshopState {
  const ContinueWorkshopState({this.lifecycle});

  final SessionLifecycleState? lifecycle;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is ContinueWorkshopState && lifecycle == other.lifecycle;

  @override
  int get hashCode => Object.hash(ContinueWorkshopState, lifecycle);
}
