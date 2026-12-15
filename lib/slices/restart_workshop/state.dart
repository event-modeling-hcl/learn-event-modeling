import '../../bounded_contexts/workshop/api.dart';

final class RestartWorkshopState {
  const RestartWorkshopState({this.lifecycle});

  final SessionLifecycleState? lifecycle;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is RestartWorkshopState && lifecycle == other.lifecycle;

  @override
  int get hashCode => lifecycle.hashCode;

  @override
  String toString() => 'RestartWorkshopState(lifecycle: $lifecycle)';
}
