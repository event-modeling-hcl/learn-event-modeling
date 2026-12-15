import '../../bounded_contexts/workshop/api.dart';

/// Command to advance the workshop to the next stage.
final class ContinueWorkshopCommand {
  const ContinueWorkshopCommand({required this.sessionId});

  final SessionId sessionId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is ContinueWorkshopCommand && sessionId == other.sessionId;

  @override
  int get hashCode => Object.hash(ContinueWorkshopCommand, sessionId);
}
