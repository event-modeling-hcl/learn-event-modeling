import '../../bounded_contexts/workshop/api.dart';

final class StartWorkshopState {
  const StartWorkshopState({this.lifecycle});

  final SessionLifecycleState? lifecycle;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is StartWorkshopState && lifecycle == other.lifecycle;

  @override
  int get hashCode => Object.hash(StartWorkshopState, lifecycle);

  @override
  String toString() => 'StartWorkshopState(lifecycle: $lifecycle)';
}
