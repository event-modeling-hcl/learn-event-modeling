import '../../bounded_contexts/workshop/api.dart';

final class WriteRuleCommand {
  const WriteRuleCommand({
    required this.sessionId,
    required this.givenCase,
    required this.whenAction,
    required this.thenOutcome,
  });
  final SessionId sessionId;
  final GivenCase givenCase;
  final WhenAction whenAction;
  final ThenOutcome thenOutcome;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WriteRuleCommand &&
          sessionId == other.sessionId &&
          givenCase == other.givenCase &&
          whenAction == other.whenAction &&
          thenOutcome == other.thenOutcome;
  @override
  int get hashCode => Object.hash(WriteRuleCommand, sessionId, givenCase, whenAction, thenOutcome);
}
