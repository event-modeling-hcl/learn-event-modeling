import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/hang_fact_note/command.dart';
import 'package:learn_event_modeling/slices/hang_fact_note/decider.dart';
import 'package:learn_event_modeling/slices/hang_fact_note/repository.dart';
import 'package:test/test.dart';

import '../../support/application/decider_test_event_sourced_dsl.dart';

void main() {
  test('HangFactNoteEventRepository loads stream and persists hung note', () async {
    final sid = SessionId('session-1');
    final initial = [
      StageFinishedEvent(sessionId: sid, stage: Stage('listening')),
      StageFinishedEvent(sessionId: SessionId('other'), stage: Stage('listening')),
    ];
    final store = InMemoryEventStore(extractTags: (e) => workshopEventTags(e as WorkshopEvent), initialEvents: initial);
    final repo = HangFactNoteEventRepository(store);
    final cmd = HangFactNoteCommand(sessionId: sid, factName: FactName('Bike received'), place: Place(1));
    final expected = FactNoteHungEvent(sessionId: sid, factName: FactName('Bike received'), place: Place(1));
    await hangFactNoteDecider.givenEventRepository(repo).whenCommand(cmd).thenEvents([expected]);
    expect(store.events.last, expected);
  });
}
