import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import '../../platform/event_store/event_store.dart';
import 'query.dart';

const _consumedTypes = [
  StageFinishedEvent,
  QuestionAnsweredEvent,
  AnswerMissedEvent,
  OpenQuestionHungEvent,
  PhraseStruckEvent,
  FactNoteMisplacedEvent,
  RuleAttemptRejectedEvent,
];

final class CurrentQuestionEphemeralViewRepository
    implements EphemeralViewRepository<WorkshopEvent, CurrentQuestionQuery> {
  CurrentQuestionEphemeralViewRepository(this._store);

  final EventStore _store;

  @override
  Stream<WorkshopEvent> fetchEvents(CurrentQuestionQuery query) =>
      _store.streamFor(tag: 'sessionId', value: query.value, eventTypes: _consumedTypes).cast<WorkshopEvent>();
}
