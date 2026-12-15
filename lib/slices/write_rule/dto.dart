import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';

final class WriteRuleDto {
  const WriteRuleDto({
    required this.sessionId,
    required this.givenCase,
    required this.whenAction,
    required this.thenOutcome,
  });
  factory WriteRuleDto.fromMap(Map<String, Object?> input) {
    if (input case {
      'sessionId': final String s,
      'givenCase': final String g,
      'whenAction': final String w,
      'thenOutcome': final String t,
    }) {
      return WriteRuleDto(sessionId: s, givenCase: g, whenAction: w, thenOutcome: t);
    }
    throw const FormatException('Expected String fields: sessionId, givenCase, whenAction, thenOutcome.');
  }
  final String sessionId, givenCase, whenAction, thenOutcome;
  // No field_source on screen->command in HCL; maps screen fields by identical names plus generated sessionId.
  WriteRuleCommand toCommand() => WriteRuleCommand(
    sessionId: SessionId(sessionId),
    givenCase: GivenCase(givenCase),
    whenAction: WhenAction(whenAction),
    thenOutcome: ThenOutcome(thenOutcome),
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WriteRuleDto &&
          sessionId == other.sessionId &&
          givenCase == other.givenCase &&
          whenAction == other.whenAction &&
          thenOutcome == other.thenOutcome;
  @override
  int get hashCode => Object.hash(WriteRuleDto, sessionId, givenCase, whenAction, thenOutcome);
}
