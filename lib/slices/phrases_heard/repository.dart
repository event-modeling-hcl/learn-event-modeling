import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import '../../platform/event_store/event_store.dart';
import 'query.dart';

final class PhrasesHeardEphemeralViewRepository implements EphemeralViewRepository<WorkshopEvent, PhrasesHeardQuery> {
  PhrasesHeardEphemeralViewRepository(this._store);

  final EventStore _store;

  @override
  Stream<WorkshopEvent> fetchEvents(PhrasesHeardQuery query) => _store
      .streamFor(
        tag: 'sessionId',
        value: query.sessionId.value,
        eventTypes: const [FactFoundEvent, PhraseStruckEvent],
      )
      .cast<WorkshopEvent>();
}
