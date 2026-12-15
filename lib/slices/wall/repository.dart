import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import '../../platform/event_store/event_store.dart';
import 'query.dart';

final class WallEphemeralViewRepository implements EphemeralViewRepository<WorkshopEvent, WallQuery> {
  WallEphemeralViewRepository(this._store);

  final EventStore _store;

  @override
  Stream<WorkshopEvent> fetchEvents(WallQuery query) => _store
      .streamFor(
        tag: 'sessionId',
        value: query.value,
        eventTypes: const [
          FactNoteHungEvent,
          QuestionAnsweredEvent,
          StageFinishedEvent,
          RuleWrittenEvent,
          OpenQuestionHungEvent,
        ],
      )
      .cast<WorkshopEvent>();
}
