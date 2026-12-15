import '../../bounded_contexts/workshop/api.dart';

/// Query for phrases heard from a specific expert in a workshop session.
final class PhrasesHeardQuery {
  const PhrasesHeardQuery({required this.sessionId, required this.expert});

  final SessionId sessionId;
  final Expert expert;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is PhrasesHeardQuery && sessionId == other.sessionId && expert == other.expert;

  @override
  int get hashCode => Object.hash(PhrasesHeardQuery, sessionId, expert);

  @override
  String toString() => 'PhrasesHeardQuery(sessionId: $sessionId, expert: $expert)';
}
