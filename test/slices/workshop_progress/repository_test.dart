import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/workshop_progress/repository.dart';
import 'package:test/test.dart';

void main() {
  final sessionId = SessionId('session-1');
  List<({String tag, String value})> tags(Object event) => workshopEventTags(event as WorkshopEvent);

  test('loads only WorkshopStartedEvent, StageFinishedEvent, and OpenQuestionHungEvent for target sessionId', () async {
    final started = WorkshopStartedEvent(sessionId: sessionId);
    final ignored = FactFoundEvent(
      sessionId: sessionId,
      expert: Expert('S'),
      phrase: Phrase('P'),
      factName: FactName('f'),
    );
    final otherSession = StageFinishedEvent(sessionId: SessionId('session-2'), stage: Stage('listening'));
    final stageFinished = StageFinishedEvent(sessionId: sessionId, stage: Stage('listening'));
    final questionHung = OpenQuestionHungEvent(sessionId: sessionId, openQuestion: OpenQuestion('Q?'));
    final store = InMemoryEventStore(
      extractTags: tags,
      initialEvents: [started, ignored, otherSession, stageFinished, questionHung],
    );

    final loaded = await WorkshopProgressEphemeralViewRepository(store).fetchEvents(sessionId).toList();
    expect(loaded, [started, stageFinished, questionHung]);
  });
}
