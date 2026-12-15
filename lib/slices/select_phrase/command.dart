import '../../bounded_contexts/workshop/api.dart';

final class SelectPhraseCommand {
  const SelectPhraseCommand({required this.sessionId, required this.expert, required this.phrase});
  final SessionId sessionId;
  final Expert expert;
  final Phrase phrase;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SelectPhraseCommand && sessionId == other.sessionId && expert == other.expert && phrase == other.phrase;
  @override
  int get hashCode => Object.hash(sessionId, expert, phrase);
}
