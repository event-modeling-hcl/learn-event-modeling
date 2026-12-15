import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import '../../platform/event_store/event_store.dart';
import 'command.dart';

final class HangFactNoteEventRepository
    with EventRepositoryDefaults<HangFactNoteCommand, WorkshopEvent>
    implements EventRepository<HangFactNoteCommand, WorkshopEvent, NoMetadata, NoMetadata> {
  HangFactNoteEventRepository(this._store);
  final EventStore _store;

  @override
  Stream<WorkshopEvent> fetchEvents(HangFactNoteCommand command) => _store
      .streamFor(
        tag: 'sessionId',
        value: command.sessionId.value,
        eventTypes: const [
          WorkshopStartedEvent,
          FactFoundEvent,
          PhraseStruckEvent,
          StageFinishedEvent,
          FactNoteHungEvent,
          FactNoteMisplacedEvent,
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
