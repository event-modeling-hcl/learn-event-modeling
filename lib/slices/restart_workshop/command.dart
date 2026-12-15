import '../../bounded_contexts/workshop/api.dart';

final class RestartWorkshopCommand {
  const RestartWorkshopCommand({required this.sessionId});

  final SessionId sessionId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is RestartWorkshopCommand && sessionId == other.sessionId;

  @override
  int get hashCode => sessionId.hashCode;

  @override
  String toString() => 'RestartWorkshopCommand(sessionId: $sessionId)';
}
