import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/slices/workshop_result/state.dart';
import 'package:learn_event_modeling/slices/workshop_result/view.dart';
import 'package:test/test.dart';

import '../../support/domain/view_test_dsl.dart';

void main() {
  final s1 = SessionId('session-1');
  const defaultQ = 'What happens when the customer declines the price?';
  final defaultModel = renderBikeRepairShopModel(defaultQ);
  final q = EveQuestion('q');
  final misplaced = FactNoteMisplacedEvent(
    sessionId: s1,
    factName: FactName('Price accepted'),
    place: Place(1),
    eveQuestion: EveQuestion('Can a customer accept a price that nobody proposed?'),
  );
  AnswerMissedEvent missed(String id, String topic) => AnswerMissedEvent(
    sessionId: s1,
    questionId: QuestionId(id),
    option: Option('Rosa remembers the number'),
    topic: Topic(topic),
    eveQuestion: EveQuestion('What happens on the day when Rosa is ill?'),
  );
  final missedInfo = missed('source_of_phone_number', 'information');
  final hung = OpenQuestionHungEvent(sessionId: s1, openQuestion: OpenQuestion(defaultQ));
  final finished = StageFinishedEvent(sessionId: s1, stage: Stage('reviewing'));
  final twoMistakesState = WorkshopResultState(
    topicsToRethink: const ['the order of events', 'where information comes from'],
    modelFile: defaultModel,
  );

  group('appear', () {
    test(
      'the_result_after_two_mistakes',
      () => workshopResultView.givenEvents([misplaced, missedInfo, hung, finished]).thenState(twoMistakesState),
    );
    test(
      'the_result_without_a_mistake',
      () => workshopResultView
          .givenEvents([hung, finished])
          .thenState(WorkshopResultState(topicsToRethink: const [], modelFile: defaultModel)),
    );
  });

  test('escapes custom open question as HCL string and falls back when blank', () {
    final custom = OpenQuestionHungEvent(
      sessionId: s1,
      openQuestion: OpenQuestion('  What if\n\t "Rosa"\\Idris says \${x} %{y}?  '),
    );
    final customState = workshopResultView.evolve(workshopResultView.initialState, custom);
    expect(customState.modelFile, contains(r'question    = "What if \"Rosa\"\\Idris says $${x} %%{y}?"'));
    final blank = OpenQuestionHungEvent(sessionId: s1, openQuestion: OpenQuestion('  \n\t '));
    expect(workshopResultView.evolve(customState, blank).modelFile, defaultModel);
  });

  test('deduplicates topics, excludes review, and maps all non-review topics after reviewing', () {
    final events = <WorkshopEvent>[
      PhraseStruckEvent(sessionId: s1, expert: Expert('Rosa'), phrase: Phrase('p'), eveQuestion: q),
      misplaced,
      misplaced,
      missed('q1', 'command'),
      missedInfo,
      RuleAttemptRejectedEvent(
        sessionId: s1,
        givenCase: GivenCase('g'),
        whenAction: WhenAction('w'),
        thenOutcome: ThenOutcome('t'),
        eveQuestion: q,
      ),
      missed('q2', 'open_question'),
      missed('q3', 'review'),
      StageFinishedEvent(sessionId: s1, stage: Stage('ordering')),
      finished,
    ];
    workshopResultView
        .givenEvents(events)
        .thenState(
          WorkshopResultState(
            topicsToRethink: const [
              'what an event is',
              'the order of events',
              'what a command is',
              'where information comes from',
              'how to find a rule',
              'what to do with an open question',
            ],
            modelFile: defaultModel,
          ),
        );
  });

  // @requires given is the scenario event list
  // @ensures fold(initialState, given) == then
  test('fold of given events yields expected state', () {
    final given = [misplaced, missedInfo, hung, finished];
    expect(given.fold(workshopResultView.initialState, workshopResultView.evolve), twoMistakesState);
  });

  // @requires event is not consumed by the view
  // @ensures evolve(s, event) == s
  test('ignores unconsumed events', () {
    final finishedState = [misplaced, hung, finished].fold(workshopResultView.initialState, workshopResultView.evolve);
    final unconsumed = [
      WorkshopStartedEvent(sessionId: s1),
      FactFoundEvent(sessionId: s1, expert: Expert('Rosa'), phrase: Phrase('p'), factName: FactName('f')),
    ];
    for (final state in [workshopResultView.initialState, finishedState]) {
      for (final event in unconsumed) {
        expect(workshopResultView.evolve(state, event), state);
      }
    }
  });
}
