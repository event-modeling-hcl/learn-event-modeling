import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/hang_open_question/command.dart';
import 'package:learn_event_modeling/slices/hang_open_question/decider.dart';
import 'package:learn_event_modeling/slices/hang_open_question/repository.dart';
import 'package:test/test.dart';

import '../../support/application/decider_test_event_sourced_dsl.dart';

void main() {
  test('repository fetches session lifecycle events and aggregate persists OpenQuestionHungEvent', () async {
    final sid = SessionId('session-1');
    final stageEvent = StageFinishedEvent(sessionId: sid, stage: Stage('asking_about_open_question'));
    final store = InMemoryEventStore(
      extractTags: (e) => workshopEventTags(e as WorkshopEvent),
      initialEvents: [
        WorkshopStartedEvent(sessionId: SessionId('session-2')),
        FactFoundEvent(sessionId: sid, expert: Expert('rosa'), phrase: Phrase('p'), factName: FactName('f')),
        stageEvent,
      ],
    );
    final repo = HangOpenQuestionEventRepository(store);
    const q = 'Does a customer who says no pay for the check?';
    final cmd = HangOpenQuestionCommand(sessionId: sid, openQuestion: OpenQuestion('  $q  '));
    expect(await repo.fetchEvents(cmd).toList(), [stageEvent]);
    final expected = OpenQuestionHungEvent(sessionId: sid, openQuestion: OpenQuestion(q));
    await hangOpenQuestionDecider.givenEventRepository(repo).whenCommand(cmd).thenEvents([expected]);
    expect(store.events.last, expected);
  });
}
