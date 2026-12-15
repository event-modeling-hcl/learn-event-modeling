import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/restart_workshop/command.dart';
import 'package:learn_event_modeling/slices/restart_workshop/decider.dart';
import 'package:learn_event_modeling/slices/restart_workshop/repository.dart';
import 'package:test/test.dart';

import '../../support/application/decider_test_event_sourced_dsl.dart';

void main() {
  test('repository fetches session lifecycle events and saves WorkshopRestartedEvent', () async {
    final s1 = SessionId('session-1');
    final store = InMemoryEventStore(
      extractTags: (e) => workshopEventTags(e as WorkshopEvent),
      initialEvents: [
        WorkshopStartedEvent(sessionId: s1),
        FactFoundEvent(sessionId: s1, expert: Expert('rosa'), phrase: Phrase('p'), factName: FactName('f')),
        WorkshopStartedEvent(sessionId: SessionId('session-2')),
      ],
    );
    final repo = RestartWorkshopEventRepository(store);
    final command = RestartWorkshopCommand(sessionId: s1);
    final restarted = WorkshopRestartedEvent(sessionId: s1);
    expect(await repo.fetchEvents(command).toList(), [WorkshopStartedEvent(sessionId: s1)]);
    await restartWorkshopDecider.givenEventRepository(repo).whenCommand(command).thenEvents([restarted]);
    expect(store.events.last, restarted);
  });
}
