import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/slices/continue_workshop/command.dart';
import 'package:learn_event_modeling/slices/continue_workshop/decider.dart';
import 'package:test/test.dart';

import '../../support/domain/decider_test_dsl.dart';

void main() {
  final s1 = SessionId('session-1');
  final cmd = ContinueWorkshopCommand(sessionId: s1);
  final decider = continueWorkshopDecider;
  final started = WorkshopStartedEvent(sessionId: s1);
  final hung = OpenQuestionHungEvent(sessionId: s1, openQuestion: OpenQuestion('Decline?'));
  FactFoundEvent fact(String e, String p, String f) =>
      FactFoundEvent(sessionId: s1, expert: Expert(e), phrase: Phrase(p), factName: FactName(f));
  StageFinishedEvent finished(String stage) => StageFinishedEvent(sessionId: s1, stage: Stage(stage));

  final sixFactsGiven = <WorkshopEvent>[
    started,
    fact('rosa', 'I receive the bike', 'Bike received'),
    fact('rosa', 'the customer accepts the price', 'Price accepted'),
    fact('rosa', 'I give the bike back', 'Bike returned'),
    fact('idris', 'I tell the customer the price', 'Price proposed'),
    fact('idris', 'I start the repair', 'Repair started'),
    fact('idris', 'I finish it', 'Repair finished'),
  ];

  group('happy_path', () {
    test('six_facts_go_to_the_wall', () async {
      await decider.givenEvents(sixFactsGiven).whenCommand(cmd).thenEvents([finished('listening')]);
    });
    test('advances through all stages including reviewing after OpenQuestionHungEvent', () async {
      final history = <WorkshopEvent>[started];
      for (final stage in const [
        'listening',
        'ordering',
        'naming_decisions',
        'finding_information',
        'asking_about_rule',
        'writing_rule',
        'learning_automations',
        'asking_about_open_question',
      ]) {
        await decider.givenEvents(history).whenCommand(cmd).thenEvents([finished(stage)]);
        history.add(finished(stage));
      }
      await decider.givenEvents(history).whenCommand(cmd).thenEvents(const []);
      history.add(hung);
      for (final stage in const ['reviewing', 'finished', 'iteration_two', 'iteration_three']) {
        await decider.givenEvents(history).whenCommand(cmd).thenEvents([finished(stage)]);
        history.add(finished(stage));
      }
      await decider.givenEvents(history).whenCommand(cmd).thenEvents(const []);
    });
  });

  group('continue_only_when_ready', () {
    test('emits nothing before start, at completed, or after restart', () async {
      await decider.givenEvents(const []).whenCommand(cmd).thenEvents(const []);
      await decider
          .givenEvents([
            hung,
            finished('reviewing'),
            finished('finished'),
            finished('iteration_two'),
            finished('iteration_three'),
          ])
          .whenCommand(cmd)
          .thenEvents(const []);
      await decider.givenEvents([started, WorkshopRestartedEvent(sessionId: s1)]).whenCommand(cmd).thenEvents(const []);
    });
  });

  group('property laws', () {
    // @requires state == fold(initialState, given)
    // @ensures decide(command, state) is deterministic and yields StageFinishedEvent('listening')
    test('decide after fold determinism', () async {
      final state = sixFactsGiven.fold(decider.initialState, decider.evolve);
      final first = await decider.decide(cmd, state).toList();
      expect(first, [finished('listening')]);
      expect(await decider.decide(cmd, state).toList(), first);
    });
    // @ensures fold(s0, a ++ b) == fold(fold(s0, a), b)
    test('fold preserves order', () {
      final events = <WorkshopEvent>[started, finished('listening'), hung, finished('reviewing')];
      for (var i = 0; i <= events.length; i++) {
        final whole = events.fold(decider.initialState, decider.evolve);
        final prefix = events.sublist(0, i).fold(decider.initialState, decider.evolve);
        expect(events.sublist(i).fold(prefix, decider.evolve), whole);
      }
    });
  });
}
