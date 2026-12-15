import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/slices/hang_fact_note/command.dart';
import 'package:learn_event_modeling/slices/hang_fact_note/decider.dart';
import 'package:learn_event_modeling/slices/hang_fact_note/errors.dart';
import 'package:test/test.dart';

import '../../support/domain/decider_test_dsl.dart';

void main() {
  final sid = SessionId('session-1');
  final given = [StageFinishedEvent(sessionId: sid, stage: Stage('listening'))];
  HangFactNoteCommand cmd(String? fact, int place) =>
      HangFactNoteCommand(sessionId: sid, factName: fact == null ? null : FactName(fact), place: Place(place));
  FactNoteHungEvent hung(String fact, int place) =>
      FactNoteHungEvent(sessionId: sid, factName: FactName(fact), place: Place(place));
  FactNoteMisplacedEvent misplaced(String f, int p, String q) =>
      FactNoteMisplacedEvent(sessionId: sid, factName: FactName(f), place: Place(p), eveQuestion: EveQuestion(q));

  group('happy_path', () {
    test('a_note_at_its_moment', () async {
      final expected = hung('Bike received', 1);
      await hangFactNoteDecider.givenEvents(given).whenCommand(cmd('Bike received', 1)).thenEvents([expected]);
    });
  });

  group('alternative_path', () {
    test('a_note_too_early', () async {
      final expected = misplaced('Price accepted', 1, 'Can a customer accept a price that nobody proposed?');
      await hangFactNoteDecider.givenEvents(given).whenCommand(cmd('Price accepted', 1)).thenEvents([expected]);
    });

    test('a_note_too_late', () async {
      final expected = misplaced('Bike received', 2, 'What can happen in the shop before the bike is there?');
      await hangFactNoteDecider.givenEvents(given).whenCommand(cmd('Bike received', 2)).thenEvents([expected]);
    });
  });

  group('refused_input', () {
    test('no_note_in_the_hand', () async {
      await hangFactNoteDecider
          .givenEvents(given)
          .whenCommand(cmd(null, 3))
          .thenError(
            isA<NoNoteInHandError>().having(
              (e) => e.message,
              'message',
              'Which fact do you want to hang there? Take a note first.',
            ),
          );
    });
  });

  group('property_laws', () {
    // @requires state == fold(initialState, given)
    // @ensures decide(command, state) is deterministic and yields expected events
    test('decide after fold is deterministic', () async {
      final state = given.fold(hangFactNoteDecider.initialState, hangFactNoteDecider.evolve);
      final first = await hangFactNoteDecider.decide(cmd('Price proposed', 2), state).toList();
      expect(first, [hung('Price proposed', 2)]);
      expect(await hangFactNoteDecider.decide(cmd('Price proposed', 2), state).toList(), first);
    });

    // @ensures fold(s0, a ++ b) == fold(fold(s0, a), b)
    test('fold preserves order', () {
      final d = hangFactNoteDecider;
      final events = [WorkshopStartedEvent(sessionId: sid), given.single, hung('Bike received', 1)];
      for (final i in [0, 1, 2, 3]) {
        final (a, b) = (events.sublist(0, i), events.sublist(i));
        expect(b.fold(a.fold(d.initialState, d.evolve), d.evolve), [...a, ...b].fold(d.initialState, d.evolve));
      }
    });
  });
}
