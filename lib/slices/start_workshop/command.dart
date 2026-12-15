import '../../bounded_contexts/workshop/api.dart';

final class StartWorkshopCommand {
  const StartWorkshopCommand({required this.sessionId});

  final SessionId sessionId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is StartWorkshopCommand && sessionId == other.sessionId;

  @override
  int get hashCode => Object.hash(StartWorkshopCommand, sessionId);

  @override
  String toString() => 'StartWorkshopCommand(sessionId: $sessionId)';
}
