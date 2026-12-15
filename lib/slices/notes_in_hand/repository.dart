import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import '../../platform/event_store/event_store.dart';
import 'query.dart';

final class NotesInHandEphemeralViewRepository implements EphemeralViewRepository<WorkshopEvent, NotesInHandQuery> {
  NotesInHandEphemeralViewRepository(this._store);

  final EventStore _store;

  @override
  Stream<WorkshopEvent> fetchEvents(NotesInHandQuery query) => _store
      .streamFor(
        tag: 'sessionId',
        value: query.value,
        eventTypes: const [FactFoundEvent, FactNoteHungEvent],
      )
      .cast<WorkshopEvent>();
}
