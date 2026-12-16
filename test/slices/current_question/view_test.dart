import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/slices/current_question/state.dart';
import 'package:learn_event_modeling/slices/current_question/view.dart';
import 'package:test/test.dart';

import '../../support/domain/view_test_dsl.dart';

void main() {
  final sid = SessionId('session-1');
  final orderingFinished = StageFinishedEvent(sessionId: sid, stage: Stage('ordering'));
  final missedCommand = AnswerMissedEvent(
    sessionId: sid,
    questionId: QuestionId('decision_for_bike_received'),
    option: Option('Open the form'),
    topic: Topic('command'),
    eveQuestion: EveQuestion('Is anything decided when a form opens?'),
  );
  final misplaced = FactNoteMisplacedEvent(
    sessionId: sid,
    factName: FactName('Price accepted'),
    place: Place(1),
    eveQuestion: EveQuestion('Can a customer accept a price that nobody proposed?'),
  );
  final missedInfo = AnswerMissedEvent(
    sessionId: sid,
    questionId: QuestionId('source_of_phone_number'),
    option: Option('Rosa remembers the number'),
    topic: Topic('information'),
    eveQuestion: EveQuestion('What happens on the day when Rosa is ill?'),
  );
  final hung = OpenQuestionHungEvent(
    sessionId: sid,
    openQuestion: OpenQuestion('What happens when the customer declines the price?'),
  );
  final firstQuestion = CurrentQuestionState(questionId: QuestionId('decision_for_bike_received'));
  final struckFirst = CurrentQuestionState(
    questionId: QuestionId('decision_for_bike_received'),
    struckOptions: [Option('Open the form')],
  );

  group('appear', () {
    test(
      'the_first_decision_question',
      () => currentQuestionView.givenEvents([orderingFinished]).thenState(firstQuestion),
    );
  });

  group('change', () {
    test(
      'a_missed_option_is_struck',
      () => currentQuestionView.givenEvents([orderingFinished, missedCommand]).thenState(struckFirst),
    );
    test('the_review_asks_about_hard_topics', () {
      currentQuestionView
          .givenEvents([misplaced, missedInfo, hung])
          .thenState(
            CurrentQuestionState(
              questionId: QuestionId('review_order'),
              reviewIntro: 'Some answers were not easy for you. I ask again, with another business.',
            ),
          );
    });
    test('no_mistake_gives_one_review_question', () {
      currentQuestionView
          .givenEvents([hung])
          .thenState(
            CurrentQuestionState(
              questionId: QuestionId('review_information'),
              reviewIntro: 'Each first answer was correct. One more question, with another business.',
            ),
          );
    });
    test('advances through automation, translation, and iteration 2-3 questions', () {
      QuestionAnsweredEvent ok(String id) => QuestionAnsweredEvent(
        sessionId: sid,
        questionId: QuestionId(id),
        option: Option('o'),
        eveReply: EveReply('ok'),
      );
      currentQuestionView
          .givenEvents([StageFinishedEvent(sessionId: sid, stage: Stage('writing_rule'))])
          .thenState(CurrentQuestionState(questionId: QuestionId('automation_for_quote')));
      currentQuestionView
          .givenEvents([
            StageFinishedEvent(sessionId: sid, stage: Stage('writing_rule')),
            ok('automation_for_quote'),
          ])
          .thenState(CurrentQuestionState(questionId: QuestionId('translation_for_payment')));
      currentQuestionView
          .givenEvents([StageFinishedEvent(sessionId: sid, stage: Stage('finished'))])
          .thenState(CurrentQuestionState(questionId: QuestionId('iter2_information_completeness')));
      currentQuestionView
          .givenEvents([
            StageFinishedEvent(sessionId: sid, stage: Stage('finished')),
            ok('iter2_information_completeness'),
          ])
          .thenState(CurrentQuestionState(questionId: QuestionId('iter2_bounded_slice')));
      currentQuestionView
          .givenEvents([StageFinishedEvent(sessionId: sid, stage: Stage('iteration_two'))])
          .thenState(CurrentQuestionState(questionId: QuestionId('iter3_delete_slice')));
      currentQuestionView
          .givenEvents([
            StageFinishedEvent(sessionId: sid, stage: Stage('iteration_two')),
            ok('iter3_delete_slice'),
          ])
          .thenState(CurrentQuestionState(questionId: QuestionId('iter3_add_decline')));
    });
  });

  group('property_laws', () {
    // @requires given is the scenario event list
    // @ensures fold(initialState, given) == then
    test('fold of given events yields expected state', () {
      final actual = <WorkshopEvent>[
        orderingFinished,
        missedCommand,
      ].fold(currentQuestionView.initialState, currentQuestionView.evolve);
      expect(actual, struckFirst);
    });
    // @requires event is not consumed by the view
    // @ensures evolve(s, event) == s
    test('ignores unconsumed events', () {
      final unconsumed = <WorkshopEvent>[
        WorkshopStartedEvent(sessionId: sid),
        FactFoundEvent(
          sessionId: sid,
          expert: Expert('Rosa'),
          phrase: Phrase('bike arrives'),
          factName: FactName('Bike received'),
        ),
      ];
      for (final state in [currentQuestionView.initialState, firstQuestion]) {
        for (final event in unconsumed) {
          expect(currentQuestionView.evolve(state, event), state);
        }
      }
    });
  });
}
