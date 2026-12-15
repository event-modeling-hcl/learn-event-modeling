import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/current_question/repository.dart';
import 'package:test/test.dart';

void main() {
  final sid = SessionId('session-1');
  List<({String tag, String value})> tags(Object event) => workshopEventTags(event as WorkshopEvent);

  test('loads only consumed events for target sessionId', () async {
    final started = WorkshopStartedEvent(sessionId: sid);
    final stageFinished = StageFinishedEvent(sessionId: sid, stage: Stage('ordering'));
    final otherSession = StageFinishedEvent(sessionId: SessionId('session-2'), stage: Stage('ordering'));
    final struck = PhraseStruckEvent(
      sessionId: sid,
      expert: Expert('Rosa'),
      phrase: Phrase('open form'),
      eveQuestion: EveQuestion('Fact?'),
    );
    final store = InMemoryEventStore(extractTags: tags, initialEvents: [started, stageFinished, otherSession, struck]);
    final loaded = await CurrentQuestionEphemeralViewRepository(store).fetchEvents(sid).toList();
    expect(loaded, [stageFinished, struck]);
  });
}
