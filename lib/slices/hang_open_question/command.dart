import '../../bounded_contexts/workshop/api.dart';

final class HangOpenQuestionCommand {
  const HangOpenQuestionCommand({required this.sessionId, required this.openQuestion});

  final SessionId sessionId;
  final OpenQuestion openQuestion;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HangOpenQuestionCommand && sessionId == other.sessionId && openQuestion == other.openQuestion;

  @override
  int get hashCode => Object.hash(sessionId, openQuestion);
}
