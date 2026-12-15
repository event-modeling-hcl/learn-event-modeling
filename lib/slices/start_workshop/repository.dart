import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import '../../platform/event_store/event_store.dart';
import 'command.dart';

final class StartWorkshopEventRepository
    with EventRepositoryDefaults<StartWorkshopCommand, WorkshopEvent>
    implements EventRepository<StartWorkshopCommand, WorkshopEvent, NoMetadata, NoMetadata> {
  StartWorkshopEventRepository(this._store);

  final EventStore _store;

  @override
  Stream<WorkshopEvent> fetchEvents(StartWorkshopCommand command) => _store
      .streamFor(
        tag: 'sessionId',
        value: command.sessionId.value,
        eventTypes: const [WorkshopStartedEvent, WorkshopRestartedEvent],
      )
      .cast<WorkshopEvent>();

  @override
  Stream<WorkshopEvent> save(Stream<WorkshopEvent> events) => _store.append(events).cast<WorkshopEvent>();
}
