import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import '../../platform/event_store/event_store.dart';
import 'command.dart';

final class RestartWorkshopEventRepository
    with EventRepositoryDefaults<RestartWorkshopCommand, WorkshopEvent>
    implements EventRepository<RestartWorkshopCommand, WorkshopEvent, NoMetadata, NoMetadata> {
  RestartWorkshopEventRepository(this._store);

  final EventStore _store;

  @override
  Stream<WorkshopEvent> fetchEvents(RestartWorkshopCommand command) => _store
      .streamFor(
        tag: 'sessionId',
        value: command.sessionId.value,
        eventTypes: const [WorkshopStartedEvent, StageFinishedEvent, OpenQuestionHungEvent, WorkshopRestartedEvent],
      )
      .cast<WorkshopEvent>();

  @override
  Stream<WorkshopEvent> save(Stream<WorkshopEvent> events) => _store.append(events).cast<WorkshopEvent>();
}
