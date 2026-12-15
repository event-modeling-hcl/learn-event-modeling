import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import '../../platform/event_store/event_store.dart';
import 'command.dart';

/// Event repository loading session lifecycle events for [ContinueWorkshopCommand].
final class ContinueWorkshopEventRepository
    with EventRepositoryDefaults<ContinueWorkshopCommand, WorkshopEvent>
    implements EventRepository<ContinueWorkshopCommand, WorkshopEvent, NoMetadata, NoMetadata> {
  ContinueWorkshopEventRepository(this._store);

  final EventStore _store;

  @override
  Stream<WorkshopEvent> fetchEvents(ContinueWorkshopCommand command) => _store
      .streamFor(
        tag: 'sessionId',
        value: command.sessionId.value,
        eventTypes: const [WorkshopStartedEvent, StageFinishedEvent, OpenQuestionHungEvent, WorkshopRestartedEvent],
      )
      .cast<WorkshopEvent>();

  @override
  Stream<WorkshopEvent> save(Stream<WorkshopEvent> events) => _store.append(events).cast<WorkshopEvent>();
}
