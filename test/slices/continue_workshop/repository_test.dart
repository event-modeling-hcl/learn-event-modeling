import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/continue_workshop/command.dart';
import 'package:learn_event_modeling/slices/continue_workshop/decider.dart';
import 'package:learn_event_modeling/slices/continue_workshop/repository.dart';
import 'package:test/test.dart';

import '../../support/application/decider_test_event_sourced_dsl.dart';

void main() {
  test('ContinueWorkshopEventRepository loads session lifecycle events and saves StageFinishedEvent', () async {
    final s1 = SessionId('session-1');
    final s2 = SessionId('session-2');
    final store = InMemoryEventStore(
      extractTags: (event) => workshopEventTags(event as WorkshopEvent),
      initialEvents: [
        WorkshopStartedEvent(sessionId: s1),
        FactFoundEvent(sessionId: s1, expert: Expert('rosa'), phrase: Phrase('p'), factName: FactName('f')),
        StageFinishedEvent(sessionId: s2, stage: Stage('listening')),
        OpenQuestionHungEvent(sessionId: s2, openQuestion: OpenQuestion('q')),
        WorkshopRestartedEvent(sessionId: s2),
      ],
    );
    final expected = StageFinishedEvent(sessionId: s1, stage: Stage('listening'));
    await continueWorkshopDecider
        .givenEventRepository(ContinueWorkshopEventRepository(store))
        .whenCommand(ContinueWorkshopCommand(sessionId: s1))
        .thenEvents([expected]);
    expect(store.events.last, expected);
  });
}
