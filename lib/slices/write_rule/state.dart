import '../../bounded_contexts/workshop/api.dart';

final class WriteRuleState {
  const WriteRuleState({this.lifecycle});
  final SessionLifecycleState? lifecycle;
  @override
  bool operator ==(Object other) => identical(this, other) || other is WriteRuleState && lifecycle == other.lifecycle;
  @override
  int get hashCode => lifecycle.hashCode;
}
