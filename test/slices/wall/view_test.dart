import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/slices/wall/state.dart';
import 'package:learn_event_modeling/slices/wall/view.dart';
import 'package:test/test.dart';

import '../../support/domain/view_test_dsl.dart';

void main() {
  final sid = SessionId('session-1');
  WallPlace p(int n, {String? f, String? d, String? a, String? l}) =>
      WallPlace(place: n, factName: f, decisionName: d, decisionActor: a, listName: l);
  FactNoteHungEvent note(String name, int place) =>
      FactNoteHungEvent(sessionId: sid, factName: FactName(name), place: Place(place));
  QuestionAnsweredEvent ans(String id) => QuestionAnsweredEvent(
    sessionId: sid,
    questionId: QuestionId(id),
    option: Option('o'),
    eveReply: EveReply('ok'),
  );

  group('appear', () {
    test('What does the paper wall show now? - the_first_note_lights_its_place', () {
      wallView
          .givenEvents([note('Bike received', 1)])
          .thenState(
            WallState(
              places: [
                p(1, f: 'Bike received'),
                p(2),
                p(3),
                p(4),
                p(5),
                p(6),
              ],
            ),
          );
    });
  });

  group('change', () {
    test('What does the paper wall show now? - eve_writes_the_other_decisions', () {
      const f = [
        'Bike received',
        'Price proposed',
        'Price accepted',
        'Repair started',
        'Repair finished',
        'Bike returned',
      ];
      wallView
          .givenEvents([
            for (var i = 0; i < f.length; i++) note(f[i], i + 1),
            StageFinishedEvent(sessionId: sid, stage: Stage('naming_decisions')),
          ])
          .thenState(
            WallState(
              places: [
                p(1, f: f[0], d: 'Receive the bike', a: 'Shop owner, Rosa'),
                p(2, f: f[1], d: 'Propose a price', a: 'Mechanic, Idris'),
                p(3, f: f[2], d: 'Accept the price', a: 'Customer'),
                p(4, f: f[3], d: 'Start the repair', a: 'Mechanic, Idris'),
                p(5, f: f[4], d: 'Finish the repair', a: 'Mechanic, Idris'),
                p(6, f: f[5], d: 'Return the bike', a: 'Shop owner, Rosa'),
              ],
            ),
          );
    });

    test('What does the paper wall show now? - the_rule_note_hangs', () {
      wallView
          .givenEvents([
            RuleWrittenEvent(
              sessionId: sid,
              givenCase: GivenCase('The price is proposed. The customer has not answered.'),
              whenAction: WhenAction('Idris starts the repair.'),
              thenOutcome: ThenOutcome('Refused: “The customer has not accepted the price.”'),
            ),
          ])
          .thenState(WallState.initial.copyWith(ruleNote: true));
    });

    test('What does the paper wall show now? - decision answers and source_of_phone_number', () {
      wallView
          .givenEvents([
            ans('decision_for_bike_received'),
            ans('decision_for_price_proposed'),
            ans('source_of_phone_number'),
          ])
          .thenState(
            WallState(
              places: [
                p(1, d: 'Receive the bike', a: 'Shop owner, Rosa', l: 'Bikes to check'),
                p(2, d: 'Propose a price', a: 'Mechanic, Idris'),
                p(3, l: 'Repairs to start'),
                p(4),
                p(5, l: 'Bikes to return'),
                p(6),
              ],
            ),
          );
    });

    test('What does the paper wall show now? - open_question_hung', () {
      wallView
          .givenEvents([OpenQuestionHungEvent(sessionId: sid, openQuestion: OpenQuestion('Q?'))])
          .thenState(WallState.initial.copyWith(openQuestionNote: true));
    });

    test('What does the paper wall show now? - automation_and_translation_notes', () {
      wallView
          .givenEvents([
            ans('automation_for_quote'),
            ans('translation_for_payment'),
            ans('iter2_bounded_slice'),
            ans('iter3_delete_slice'),
            ans('iter3_add_decline'),
          ])
          .thenState(
            WallState.initial.copyWith(
              automationNote: true,
              translationNote: true,
              priceProblemAdded: true,
              quoteAutomationRemoved: true,
              declineSlicesAdded: true,
            ),
          );
    });
  });

  group('laws', () {
    // @requires given is a valid event history
    // @ensures fold(initialState, given) == expectedState
    test('What does the paper wall show now? - fold of given events yields expected state', () {
      final folded = [
        note('Bike received', 1),
        ans('decision_for_bike_received'),
      ].fold<WallState>(wallView.initialState, wallView.evolve);
      expect(
        folded,
        WallState(
          places: [
            p(1, f: 'Bike received', d: 'Receive the bike', a: 'Shop owner, Rosa'),
            ...WallState.initial.places.skip(1),
          ],
        ),
      );
    });

    // @requires event is not consumed by wallView
    // @ensures evolve(s, event) == s
    test('What does the paper wall show now? - ignores unconsumed events', () {
      final ex = Expert('R'), ph = Phrase('p');
      final ignored = [
        FactFoundEvent(sessionId: sid, expert: ex, phrase: ph, factName: FactName('f')),
        PhraseStruckEvent(sessionId: sid, expert: ex, phrase: ph, eveQuestion: EveQuestion('q')),
      ];
      for (final s in [WallState.initial, WallState.initial.copyWith(ruleNote: true)]) {
        for (final event in ignored) {
          expect(wallView.evolve(s, event), s);
        }
      }
    });
  });
}
