import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/slices/phrases_heard/state.dart';
import 'package:learn_event_modeling/slices/phrases_heard/view.dart';
import 'package:test/test.dart';

import '../../support/domain/view_test_dsl.dart';

void main() {
  final sessionId = SessionId('session-1');
  final rosa = Expert('rosa');
  final idris = Expert('idris');
  final view = buildPhrasesHeardView(rosa);
  final struck = PhraseStruckEvent(
    sessionId: sessionId,
    expert: rosa,
    phrase: Phrase('is often in a hurry'),
    eveQuestion: EveQuestion('A mood is real, but the shop does not record it. What changes in the shop?'),
  );
  final found = FactFoundEvent(
    sessionId: sessionId,
    expert: rosa,
    phrase: Phrase('I receive the bike'),
    factName: FactName('Bike received'),
  );
  final expected = PhrasesHeardState(
    expert: rosa,
    heard: const [
      HeardPhrase(phrase: 'is often in a hurry', struck: true),
      HeardPhrase(phrase: 'I receive the bike', factName: 'Bike received', struck: false),
    ],
    hiddenFactCount: 2,
  );

  group('appear', () {
    test(
      'rosa_tells_nothing_yet',
      () => view.givenEvents(const []).thenState(PhrasesHeardState(expert: rosa, heard: const [], hiddenFactCount: 3)),
    );
  });

  group('change', () {
    test('a_found_fact_and_a_struck_phrase', () => view.givenEvents([struck, found]).thenState(expected));
  });

  group('property_laws', () {
    test('fold yields expected state', () => expect([struck, found].fold(view.initialState, view.evolve), expected));
    test('ignores unconsumed events and events of another expert', () {
      final unconsumed = <WorkshopEvent>[
        WorkshopStartedEvent(sessionId: sessionId),
        StageFinishedEvent(sessionId: sessionId, stage: Stage('listening')),
        FactFoundEvent(sessionId: sessionId, expert: idris, phrase: Phrase('I start'), factName: FactName('Started')),
        PhraseStruckEvent(sessionId: sessionId, expert: idris, phrase: Phrase('gloves'), eveQuestion: EveQuestion('?')),
      ];
      for (final s in [view.initialState, expected]) {
        for (final e in unconsumed) {
          expect(view.evolve(s, e), s);
        }
      }
    });
  });
}
