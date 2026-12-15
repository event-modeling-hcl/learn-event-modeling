import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/start_workshop/command.dart';
import 'package:learn_event_modeling/slices/start_workshop/decider.dart';
import 'package:learn_event_modeling/slices/start_workshop/repository.dart';
import 'package:test/test.dart';

import '../../support/application/decider_test_event_sourced_dsl.dart';

void main() {
  final sessionId = SessionId('session-1');
  final command = StartWorkshopCommand(sessionId: sessionId);
  List<({String tag, String value})> tags(Object event) => workshopEventTags(event as WorkshopEvent);

  test('loads only WorkshopStartedEvent and WorkshopRestartedEvent for target sessionId', () async {
    final started = WorkshopStartedEvent(sessionId: sessionId);
    final ignoredStage = StageFinishedEvent(sessionId: sessionId, stage: Stage('listening'));
    final otherStarted = WorkshopStartedEvent(sessionId: SessionId('session-2'));
    final restarted = WorkshopRestartedEvent(sessionId: sessionId);
    final store = InMemoryEventStore(
      extractTags: tags,
      initialEvents: [started, ignoredStage, otherStarted, restarted],
    );
    final loaded = await StartWorkshopEventRepository(store).fetchEvents(command).toList();
    expect(loaded, [started, restarted]);
  });

  test('persists emitted WorkshopStartedEvent via InMemoryEventStore', () async {
    final store = InMemoryEventStore(extractTags: tags);
    final expected = WorkshopStartedEvent(sessionId: sessionId);
    await startWorkshopDecider
        .givenEventRepository(StartWorkshopEventRepository(store))
        .whenCommand(command)
        .thenEvents([expected]);
    expect(store.events, [expected]);
  });
}
