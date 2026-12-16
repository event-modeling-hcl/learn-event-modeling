import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';
import 'state.dart';

const _transitions = <SessionLifecycleState, ({String stage, SessionLifecycleState next})>{
  SessionLifecycleState.listening: (stage: 'listening', next: SessionLifecycleState.ordering),
  SessionLifecycleState.ordering: (stage: 'ordering', next: SessionLifecycleState.namingDecisions),
  SessionLifecycleState.namingDecisions: (stage: 'naming_decisions', next: SessionLifecycleState.findingInformation),
  SessionLifecycleState.findingInformation: (stage: 'finding_information', next: SessionLifecycleState.askingAboutRule),
  SessionLifecycleState.askingAboutRule: (stage: 'asking_about_rule', next: SessionLifecycleState.writingRule),
  SessionLifecycleState.writingRule: (stage: 'writing_rule', next: SessionLifecycleState.learningAutomations),
  SessionLifecycleState.learningAutomations: (
    stage: 'learning_automations',
    next: SessionLifecycleState.askingAboutOpenQuestion,
  ),
  SessionLifecycleState.askingAboutOpenQuestion: (
    stage: 'asking_about_open_question',
    next: SessionLifecycleState.writingOpenQuestion,
  ),
  SessionLifecycleState.reviewing: (stage: 'reviewing', next: SessionLifecycleState.finished),
  SessionLifecycleState.finished: (stage: 'finished', next: SessionLifecycleState.iterationTwo),
  SessionLifecycleState.iterationTwo: (stage: 'iteration_two', next: SessionLifecycleState.iterationThree),
  SessionLifecycleState.iterationThree: (stage: 'iteration_three', next: SessionLifecycleState.completed),
};

final _nextByStage = {for (final t in _transitions.values) t.stage: t.next};

/// Decider for advancing a workshop session to the next lifecycle stage.
final continueWorkshopDecider = Decider<ContinueWorkshopCommand, ContinueWorkshopState, WorkshopEvent>(
  initialState: const ContinueWorkshopState(),
  decide: (command, state) async* {
    // Decision continue_only_when_ready: no refusal; emit nothing when no transition applies.
    final transition = _transitions[state.lifecycle];
    if (transition == null) return;
    yield StageFinishedEvent(sessionId: command.sessionId, stage: Stage(transition.stage));
  },
  evolve: (state, event) => switch (event) {
    WorkshopStartedEvent() => const ContinueWorkshopState(lifecycle: SessionLifecycleState.listening),
    OpenQuestionHungEvent() => const ContinueWorkshopState(lifecycle: SessionLifecycleState.reviewing),
    WorkshopRestartedEvent() => const ContinueWorkshopState(lifecycle: SessionLifecycleState.restarted),
    StageFinishedEvent(:final stage) => switch (_nextByStage[stage.value]) {
      final next? => ContinueWorkshopState(lifecycle: next),
      null => state,
    },
    _ => state,
  },
);
