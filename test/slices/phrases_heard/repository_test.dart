import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/phrases_heard/query.dart';
import 'package:learn_event_modeling/slices/phrases_heard/repository.dart';
import 'package:test/test.dart';

void main() {
  final sessionId = SessionId('session-1');
  final rosa = Expert('rosa');
  final query = PhrasesHeardQuery(sessionId: sessionId, expert: rosa);
  List<({String tag, String value})> tags(Object event) => workshopEventTags(event as WorkshopEvent);

  test('loads only FactFoundEvent and PhraseStruckEvent for target sessionId', () async {
    final started = WorkshopStartedEvent(sessionId: sessionId);
    final struck = PhraseStruckEvent(
      sessionId: sessionId,
      expert: rosa,
      phrase: Phrase('is often in a hurry'),
      eveQuestion: EveQuestion('Why?'),
    );
    final found = FactFoundEvent(
      sessionId: sessionId,
      expert: rosa,
      phrase: Phrase('I receive the bike'),
      factName: FactName('Bike received'),
    );
    final other = FactFoundEvent(
      sessionId: SessionId('s-2'),
      expert: rosa,
      phrase: Phrase('give back'),
      factName: FactName('Bike returned'),
    );
    final store = InMemoryEventStore(extractTags: tags, initialEvents: [started, struck, found, other]);
    expect(await PhrasesHeardEphemeralViewRepository(store).fetchEvents(query).toList(), [struck, found]);
  });
}
