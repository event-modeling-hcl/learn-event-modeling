import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/slices/restart_workshop/command.dart';
import 'package:learn_event_modeling/slices/restart_workshop/decider.dart';
import 'package:learn_event_modeling/slices/restart_workshop/state.dart';
import 'package:test/test.dart';

import '../../support/domain/decider_test_dsl.dart';

void main() {
  final sessionId = SessionId('session-1');
  final started = WorkshopStartedEvent(sessionId: sessionId);
  final restarted = WorkshopRestartedEvent(sessionId: sessionId);
  final command = RestartWorkshopCommand(sessionId: sessionId);

  group('happy_path', () {
    test('restart_in_the_middle', () async {
      await restartWorkshopDecider.givenEvents([started]).whenCommand(command).thenEvents([restarted]);
    });
  });

  group('property_laws', () {
    // @requires state == fold(initialState, given)
    // @ensures decide(command, state) is deterministic and emits then events
    test('decide-after-fold determinism', () async {
      final state = [started].fold(restartWorkshopDecider.initialState, restartWorkshopDecider.evolve);
      final first = await restartWorkshopDecider.decide(command, state).toList();
      final second = await restartWorkshopDecider.decide(command, state).toList();
      expect(first, [restarted]);
      expect(second, first);
    });

    // @ensures fold(s0, a ++ b) == fold(fold(s0, a), b)
    test('fold-preserves-order', () {
      const stages = ['listening', 'ordering', 'naming_decisions', 'finding_information', 'asking_about_rule'];
      final events = <WorkshopEvent>[
        started,
        for (final s in [...stages, 'writing_rule', 'learning_automations', 'asking_about_open_question'])
          StageFinishedEvent(sessionId: sessionId, stage: Stage(s)),
        OpenQuestionHungEvent(sessionId: sessionId, openQuestion: OpenQuestion('What next?')),
        StageFinishedEvent(sessionId: sessionId, stage: Stage('reviewing')),
        StageFinishedEvent(sessionId: sessionId, stage: Stage('finished')),
        StageFinishedEvent(sessionId: sessionId, stage: Stage('iteration_two')),
        StageFinishedEvent(sessionId: sessionId, stage: Stage('iteration_three')),
        restarted,
      ];
      for (var i = 0; i <= events.length; i++) {
        final (a, b) = (events.sublist(0, i), events.sublist(i));
        final whole = [...a, ...b].fold(restartWorkshopDecider.initialState, restartWorkshopDecider.evolve);
        final init = a.fold(restartWorkshopDecider.initialState, restartWorkshopDecider.evolve);
        expect(b.fold(init, restartWorkshopDecider.evolve), whole);
      }
      final finalState = events.fold(restartWorkshopDecider.initialState, restartWorkshopDecider.evolve);
      expect(finalState, const RestartWorkshopState(lifecycle: SessionLifecycleState.restarted));
    });
  });
}
