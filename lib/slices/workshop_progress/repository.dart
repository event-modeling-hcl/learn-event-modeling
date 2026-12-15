import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import '../../platform/event_store/event_store.dart';
import 'query.dart';

final class WorkshopProgressEphemeralViewRepository
    implements EphemeralViewRepository<WorkshopEvent, WorkshopProgressQuery> {
  WorkshopProgressEphemeralViewRepository(this._store);

  final EventStore _store;

  @override
  Stream<WorkshopEvent> fetchEvents(WorkshopProgressQuery query) {
    return _store.streamForQueries([
      (tag: 'sessionId', value: query.value, eventType: WorkshopStartedEvent),
      (tag: 'sessionId', value: query.value, eventType: StageFinishedEvent),
      (tag: 'sessionId', value: query.value, eventType: OpenQuestionHungEvent),
    ]).cast<WorkshopEvent>();
  }
}
