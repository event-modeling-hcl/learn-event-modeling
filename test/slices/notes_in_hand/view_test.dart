import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/slices/notes_in_hand/state.dart';
import 'package:learn_event_modeling/slices/notes_in_hand/view.dart';
import 'package:test/test.dart';

import '../../support/domain/view_test_dsl.dart';

void main() {
  final sessionId = SessionId('session-1');
  FactFoundEvent found(String expert, String phrase, String fact) => FactFoundEvent(
    sessionId: sessionId,
    expert: Expert(expert),
    phrase: Phrase(phrase),
    factName: FactName(fact),
  );

  final foundEvents = [
    found('rosa', 'I receive the bike', 'Bike received'),
    found('rosa', 'the customer accepts the price', 'Price accepted'),
    found('rosa', 'I give the bike back', 'Bike returned'),
    found('idris', 'I tell the customer the price', 'Price proposed'),
    found('idris', 'I start the repair', 'Repair started'),
    found('idris', 'I finish it', 'Repair finished'),
  ];
  final expectedSix = NotesInHandState(notes: [for (final name in handOrder) FactName(name)]);
  final hangEvents = [
    foundEvents[0],
    foundEvents[1],
    FactNoteHungEvent(sessionId: sessionId, factName: FactName('Bike received'), place: Place(1)),
  ];
  final expectedOne = NotesInHandState(notes: [FactName('Price accepted')]);

  group('appear', () {
    test('six_notes_in_the_hand', () => notesInHandView.givenEvents(foundEvents).thenState(expectedSix));
  });

  group('disappear', () {
    test('a_hung_note_leaves_the_hand', () => notesInHandView.givenEvents(hangEvents).thenState(expectedOne));
  });

  group('property_laws', () {
    // @requires given is the scenario event list
    // @ensures fold(initialState, given) == then
    test('Which fact notes does the learner still hold in the hand? - fold of given events yields expected state', () {
      for (final c in [
        (given: <WorkshopEvent>[], expected: const NotesInHandState()),
        (given: foundEvents, expected: expectedSix),
        (given: hangEvents, expected: expectedOne),
      ]) {
        expect(c.given.fold(notesInHandView.initialState, notesInHandView.evolve), c.expected);
      }
    });

    // @requires event is not consumed by the view
    // @ensures evolve(s, event) == s
    test('Which fact notes does the learner still hold in the hand? - ignores unconsumed events', () {
      final unconsumed = <WorkshopEvent>[
        WorkshopStartedEvent(sessionId: sessionId),
        FactNoteMisplacedEvent(
          sessionId: sessionId,
          factName: FactName('Bike received'),
          place: Place(2),
          eveQuestion: EveQuestion('Does a bike get repaired before it arrives?'),
        ),
      ];
      for (final state in [const NotesInHandState(), expectedOne, expectedSix]) {
        for (final event in unconsumed) {
          expect(notesInHandView.evolve(state, event), state);
        }
      }
    });
  });
}
