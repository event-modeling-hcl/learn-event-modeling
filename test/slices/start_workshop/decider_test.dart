import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/slices/start_workshop/command.dart';
import 'package:learn_event_modeling/slices/start_workshop/decider.dart';
import 'package:test/test.dart';

import '../../support/domain/decider_test_dsl.dart';

void main() {
  final sessionId = SessionId('session-1');
  final command = StartWorkshopCommand(sessionId: sessionId);
  final started = WorkshopStartedEvent(sessionId: sessionId);
  final restarted = WorkshopRestartedEvent(sessionId: sessionId);
  final stageFinished = StageFinishedEvent(sessionId: sessionId, stage: Stage('listening'));

  group('happy_path', () {
    test('learner_is_ready', () async {
      await startWorkshopDecider.givenEvents(const []).whenCommand(command).thenEvents([started]);
    });
  });

  group('property_laws', () {
    // @requires state == fold(initialState, given)
    // @ensures decide(command, state) is deterministic and emits then events
    test('decide-after-fold determinism', () async {
      for (final given in [
        <WorkshopEvent>[],
        [started],
        [started, restarted],
      ]) {
        final state = given.fold(startWorkshopDecider.initialState, startWorkshopDecider.evolve);
        final first = await startWorkshopDecider.decide(command, state).toList();
        final second = await startWorkshopDecider.decide(command, state).toList();
        expect(first, [started]);
        expect(second, first);
      }
    });

    // @ensures fold(s0, a ++ b) == fold(fold(s0, a), b)
    test('fold-preserves-order', () {
      final events = <WorkshopEvent>[started, stageFinished, restarted];
      for (var i = 0; i <= events.length; i++) {
        final a = events.sublist(0, i);
        final b = events.sublist(i);
        final whole = [...a, ...b].fold(startWorkshopDecider.initialState, startWorkshopDecider.evolve);
        final stepwise = b.fold(
          a.fold(startWorkshopDecider.initialState, startWorkshopDecider.evolve),
          startWorkshopDecider.evolve,
        );
        expect(stepwise, whole);
      }
    });
  });
}
