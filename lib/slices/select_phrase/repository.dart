import 'package:fmodel/fmodel.dart';
import '../../bounded_contexts/workshop/api.dart';
import '../../platform/event_store/event_store.dart';
import 'command.dart';

final class SelectPhraseEventRepository
    with EventRepositoryDefaults<SelectPhraseCommand, WorkshopEvent>
    implements EventRepository<SelectPhraseCommand, WorkshopEvent, NoMetadata, NoMetadata> {
  SelectPhraseEventRepository(this._store);
  final EventStore _store;
  static const _types = [
    WorkshopStartedEvent,
    FactFoundEvent,
    PhraseStruckEvent,
    StageFinishedEvent,
    WorkshopRestartedEvent,
  ];
  @override
  Stream<WorkshopEvent> fetchEvents(SelectPhraseCommand command) =>
      _store.streamFor(tag: 'sessionId', value: command.sessionId.value, eventTypes: _types).cast<WorkshopEvent>();
  @override
  Stream<WorkshopEvent> save(Stream<WorkshopEvent> events) => _store.append(events).cast<WorkshopEvent>();
}
