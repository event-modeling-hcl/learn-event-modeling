import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/composition/vertical_slice.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/notes_in_hand/handler.dart';
import 'package:learn_event_modeling/slices/notes_in_hand/module.dart';
import 'package:learn_event_modeling/slices/notes_in_hand/repository.dart';
import 'package:learn_event_modeling/slices/notes_in_hand/service.dart';
import 'package:learn_event_modeling/slices/notes_in_hand/state.dart';
import 'package:learn_event_modeling/slices/notes_in_hand/view.dart';
import 'package:test/test.dart';

import '../../support/application/view_test_dsl.dart';

void main() {
  final sessionId = SessionId('session-1');
  FactFoundEvent found(String phrase, String fact) => FactFoundEvent(
    sessionId: sessionId,
    expert: Expert('rosa'),
    phrase: Phrase(phrase),
    factName: FactName(fact),
  );
  InMemoryEventStore newStore(List<Object> events) =>
      InMemoryEventStore(extractTags: (e) => workshopEventTags(e as WorkshopEvent), initialEvents: events);

  test('six_notes_in_the_hand via ephemeral repository', () async {
    final store = newStore([
      found('I receive the bike', 'Bike received'),
      found('the customer accepts the price', 'Price accepted'),
    ]);
    await notesInHandView
        .givenEphemeralRepository(NotesInHandEphemeralViewRepository(store))
        .whenQuery(sessionId)
        .thenState(NotesInHandState(notes: [FactName('Price accepted'), FactName('Bike received')]));
  });

  test('a_hung_note_leaves_the_hand via NotesInHandService', () async {
    final store = newStore([
      found('I receive the bike', 'Bike received'),
      found('the customer accepts the price', 'Price accepted'),
      FactNoteHungEvent(sessionId: sessionId, factName: FactName('Bike received'), place: Place(1)),
    ]);
    expect(
      await NotesInHandService(eventStore: store).query(sessionId),
      NotesInHandState(notes: [FactName('Price accepted')]),
    );
  });

  test('NotesInHandSlice registers query:notes_in_hand and validates sessionId', () async {
    final store = newStore([found('I receive the bike', 'Bike received')]);
    const slice = NotesInHandSlice();
    final apiRegistry = ApiRegistry();
    slice.registerApi(apiRegistry, AppContext(eventStore: store));
    slice.registerSerialization(SerializationRegistry());

    expect(slice.name, 'notes_in_hand');
    expect(apiRegistry.routes.containsKey('query:notes_in_hand'), isTrue);
    expect(await apiRegistry.routes['query:notes_in_hand']!({'sessionId': 'session-1'}), {
      'notes': ['Bike received'],
    });

    final handler = NotesInHandHandler(NotesInHandService(eventStore: store));
    expect(() => handler.handle(const {}), throwsArgumentError);
    expect(() => handler.handle({'sessionId': ''}), throwsArgumentError);
  });
}
