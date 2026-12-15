import 'package:fmodel/fmodel.dart';
import '../../bounded_contexts/workshop/api.dart';
import '../../platform/event_store/event_store.dart';
import 'command.dart';

final class WriteRuleEventRepository
    with EventRepositoryDefaults<WriteRuleCommand, WorkshopEvent>
    implements EventRepository<WriteRuleCommand, WorkshopEvent, NoMetadata, NoMetadata> {
  WriteRuleEventRepository(this._store);
  final EventStore _store;
  @override
  Stream<WorkshopEvent> fetchEvents(WriteRuleCommand command) => _store
      .streamFor(
        tag: 'sessionId',
        value: command.sessionId.value,
        eventTypes: const [
          WorkshopStartedEvent,
          StageFinishedEvent,
          RuleWrittenEvent,
          RuleAttemptRejectedEvent,
          OpenQuestionHungEvent,
          WorkshopRestartedEvent,
        ],
      )
      .cast<WorkshopEvent>();
  @override
  Stream<WorkshopEvent> save(Stream<WorkshopEvent> events) => _store.append(events).cast<WorkshopEvent>();
}
