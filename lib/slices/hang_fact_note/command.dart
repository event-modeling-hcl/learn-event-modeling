import '../../bounded_contexts/workshop/api.dart';

final class HangFactNoteCommand {
  const HangFactNoteCommand({required this.sessionId, this.factName, required this.place});

  final SessionId sessionId;
  final FactName? factName;
  final Place place;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HangFactNoteCommand &&
          sessionId == other.sessionId &&
          factName == other.factName &&
          place == other.place;

  @override
  int get hashCode => Object.hash(HangFactNoteCommand, sessionId, factName, place);
}
