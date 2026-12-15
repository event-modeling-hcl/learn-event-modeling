import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/select_phrase/command.dart';
import 'package:learn_event_modeling/slices/select_phrase/decider.dart';
import 'package:learn_event_modeling/slices/select_phrase/errors.dart';
import 'package:learn_event_modeling/slices/select_phrase/repository.dart';
import 'package:test/test.dart';
import '../../support/application/decider_test_event_sourced_dsl.dart';

void main() {
  test('SelectPhraseEventRepository filters by sessionId and relevant types and persists events', () async {
    final sid1 = SessionId('session-1');
    final cmd = SelectPhraseCommand(sessionId: sid1, expert: Expert('rosa'), phrase: Phrase('I receive the bike'));
    FactFoundEvent found(SessionId sid) => FactFoundEvent(
      sessionId: sid,
      expert: Expert('rosa'),
      phrase: Phrase('I receive the bike'),
      factName: FactName('Bike received'),
    );
    final store = InMemoryEventStore(
      extractTags: (e) => workshopEventTags(e as WorkshopEvent),
      initialEvents: [
        WorkshopStartedEvent(sessionId: sid1),
        found(SessionId('session-2')),
        FactNoteHungEvent(sessionId: sid1, factName: FactName('Bike received'), place: Place(1)),
      ],
    );
    final repo = SelectPhraseEventRepository(store);
    expect(await repo.fetchEvents(cmd).toList(), [WorkshopStartedEvent(sessionId: sid1)]);
    await selectPhraseDecider.givenEventRepository(repo).whenCommand(cmd).thenEvents([found(sid1)]);
    expect(store.events.last, found(sid1));
    await selectPhraseDecider.givenEventRepository(repo).whenCommand(cmd).thenError(isA<PhraseAlreadySelectedError>());
  });
}
