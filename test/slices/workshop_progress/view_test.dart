import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/slices/workshop_progress/state.dart';
import 'package:learn_event_modeling/slices/workshop_progress/view.dart';
import 'package:test/test.dart';

import '../../support/domain/view_test_dsl.dart';

void main() {
  final sessionId = SessionId('session-1');
  WorkshopProgressState expected(String current, List<String> done) => WorkshopProgressState(
    currentStep: StepName(current),
    doneSteps: [for (final s in done) StepName(s)],
  );

  group('appear', () {
    test('workshop_progress - before_the_start', () {
      workshopProgressView.givenEvents(const []).thenState(expected('Listen', []));
    });
  });

  group('change', () {
    test('workshop_progress - listening_is_done', () {
      workshopProgressView
          .givenEvents([
            WorkshopStartedEvent(sessionId: sessionId),
            StageFinishedEvent(sessionId: sessionId, stage: Stage('listening')),
          ])
          .thenState(expected('Order', ['Listen']));
    });

    test('workshop_progress - the_open_question_leads_to_the_review', () {
      workshopProgressView
          .givenEvents([
            StageFinishedEvent(sessionId: sessionId, stage: Stage('asking_about_open_question')),
            OpenQuestionHungEvent(sessionId: sessionId, openQuestion: OpenQuestion('What if customer declines?')),
          ])
          .thenState(
            expected('Review', ['Listen', 'Order', 'Decisions', 'Information', 'Rule', 'Automations', 'Open question']),
          );
    });

    test('workshop_progress - remaining stages map to expected steps', () {
      for (final (stage, current, done) in [
        ('ordering', 'Decisions', ['Listen', 'Order']),
        ('naming_decisions', 'Information', ['Listen', 'Order', 'Decisions']),
        ('finding_information', 'Rule', ['Listen', 'Order', 'Decisions', 'Information']),
        ('asking_about_rule', 'Rule', ['Listen', 'Order', 'Decisions', 'Information']),
        ('writing_rule', 'Automations', ['Listen', 'Order', 'Decisions', 'Information', 'Rule']),
        (
          'learning_automations',
          'Open question',
          ['Listen', 'Order', 'Decisions', 'Information', 'Rule', 'Automations'],
        ),
        (
          'reviewing',
          'Review',
          ['Listen', 'Order', 'Decisions', 'Information', 'Rule', 'Automations', 'Open question', 'Review'],
        ),
        (
          'finished',
          'Iter 2',
          ['Listen', 'Order', 'Decisions', 'Information', 'Rule', 'Automations', 'Open question', 'Review'],
        ),
        (
          'iteration_two',
          'Iter 3',
          ['Listen', 'Order', 'Decisions', 'Information', 'Rule', 'Automations', 'Open question', 'Review', 'Iter 2'],
        ),
        (
          'iteration_three',
          'Iter 3',
          [
            'Listen',
            'Order',
            'Decisions',
            'Information',
            'Rule',
            'Automations',
            'Open question',
            'Review',
            'Iter 2',
            'Iter 3',
          ],
        ),
      ]) {
        workshopProgressView
            .givenEvents([StageFinishedEvent(sessionId: sessionId, stage: Stage(stage))])
            .thenState(expected(current, done));
      }
    });
  });

  group('property laws', () {
    test('workshop_progress - fold of given events yields expected state', () {
      final given = [
        WorkshopStartedEvent(sessionId: sessionId),
        StageFinishedEvent(sessionId: sessionId, stage: Stage('listening')),
      ];
      expect(workshopProgressView.initialState, expected('Listen', []));
      expect(given.fold(workshopProgressView.initialState, workshopProgressView.evolve), expected('Order', ['Listen']));
    });

    test('workshop_progress - ignores unconsumed events', () {
      final states = [
        workshopProgressView.initialState,
        expected('Order', ['Listen']),
        expected('Review', ['Listen', 'Order', 'Decisions', 'Information', 'Rule', 'Open question']),
      ];
      final unconsumed = [
        FactFoundEvent(sessionId: sessionId, expert: Expert('S'), phrase: Phrase('P'), factName: FactName('f')),
        PhraseStruckEvent(
          sessionId: sessionId,
          expert: Expert('S'),
          phrase: Phrase('P'),
          eveQuestion: EveQuestion('Q'),
        ),
        WorkshopRestartedEvent(sessionId: sessionId),
      ];
      for (final state in states) {
        for (final event in unconsumed) {
          expect(workshopProgressView.evolve(state, event), state);
        }
      }
    });
  });
}
