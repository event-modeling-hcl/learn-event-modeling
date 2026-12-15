import 'package:fmodel/fmodel.dart';
import '../../bounded_contexts/workshop/api.dart';
import '../../platform/event_store/event_store.dart';
import 'command.dart';

final class AnswerQuestionEventRepository
    with EventRepositoryDefaults<AnswerQuestionCommand, WorkshopEvent>
    implements EventRepository<AnswerQuestionCommand, WorkshopEvent, NoMetadata, NoMetadata> {
  AnswerQuestionEventRepository(this._store);
  final EventStore _store;
  @override
  Stream<WorkshopEvent> fetchEvents(AnswerQuestionCommand command) => _store
      .streamFor(tag: 'sessionId', value: command.sessionId.value, eventTypes: const [AnswerMissedEvent])
      .cast<WorkshopEvent>();
  @override
  Stream<WorkshopEvent> save(Stream<WorkshopEvent> events) => _store.append(events).cast<WorkshopEvent>();
}
