import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/notes_in_hand/repository.dart';
import 'package:test/test.dart';

void main() {
  final sessionId = SessionId('session-1');
  FactFoundEvent found(SessionId sid) => FactFoundEvent(
    sessionId: sid,
    expert: Expert('rosa'),
    phrase: Phrase('I receive the bike'),
    factName: FactName('Bike received'),
  );

  test('loads only FactFoundEvent and FactNoteHungEvent for target sessionId', () async {
    final targetFound = found(sessionId);
    final hung = FactNoteHungEvent(sessionId: sessionId, factName: FactName('Bike received'), place: Place(1));
    final misplaced = FactNoteMisplacedEvent(
      sessionId: sessionId,
      factName: FactName('Price accepted'),
      place: Place(1),
      eveQuestion: EveQuestion('Why?'),
    );
    final store = InMemoryEventStore(
      extractTags: (event) => workshopEventTags(event as WorkshopEvent),
      initialEvents: [
        WorkshopStartedEvent(sessionId: sessionId),
        targetFound,
        misplaced,
        found(SessionId('session-2')),
        hung,
      ],
    );
    expect(await NotesInHandEphemeralViewRepository(store).fetchEvents(sessionId).toList(), [targetFound, hung]);
  });
}
