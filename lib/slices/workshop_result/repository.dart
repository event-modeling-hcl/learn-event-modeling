import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import '../../platform/event_store/event_store.dart';
import 'query.dart';

final class WorkshopResultEphemeralViewRepository
    implements EphemeralViewRepository<WorkshopEvent, WorkshopResultQuery> {
  WorkshopResultEphemeralViewRepository(this._store);

  final EventStore _store;

  static const _types = [
    StageFinishedEvent,
    PhraseStruckEvent,
    FactNoteMisplacedEvent,
    AnswerMissedEvent,
    RuleAttemptRejectedEvent,
    OpenQuestionHungEvent,
  ];

  @override
  Stream<WorkshopEvent> fetchEvents(WorkshopResultQuery query) =>
      _store.streamFor(tag: 'sessionId', value: query.value, eventTypes: _types).cast<WorkshopEvent>();
}
