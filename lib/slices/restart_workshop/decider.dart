import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';
import 'state.dart';

SessionLifecycleState? _nextLifecycleAfterStage(SessionLifecycleState? current, Stage stage) {
  return switch (stage.value) {
    'listening' => SessionLifecycleState.ordering,
    'ordering' => SessionLifecycleState.namingDecisions,
    'naming_decisions' => SessionLifecycleState.findingInformation,
    'finding_information' => SessionLifecycleState.askingAboutRule,
    'asking_about_rule' => SessionLifecycleState.writingRule,
    'writing_rule' => SessionLifecycleState.learningAutomations,
    'learning_automations' => SessionLifecycleState.askingAboutOpenQuestion,
    'asking_about_open_question' => SessionLifecycleState.writingOpenQuestion,
    'reviewing' => SessionLifecycleState.finished,
    'finished' => SessionLifecycleState.iterationTwo,
    'iteration_two' => SessionLifecycleState.iterationThree,
    'iteration_three' => SessionLifecycleState.completed,
    _ => current,
  };
}

final restartWorkshopDecider = Decider<RestartWorkshopCommand, RestartWorkshopState, WorkshopEvent>(
  initialState: const RestartWorkshopState(),
  decide: (command, state) async* {
    // Lifecycle declares no invalid_transition for restart_workshop; emit in any state.
    yield WorkshopRestartedEvent(sessionId: command.sessionId);
  },
  evolve: (state, event) {
    return switch (event) {
      WorkshopStartedEvent() => const RestartWorkshopState(lifecycle: SessionLifecycleState.listening),
      StageFinishedEvent(:final stage) => RestartWorkshopState(
        lifecycle: _nextLifecycleAfterStage(state.lifecycle, stage),
      ),
      OpenQuestionHungEvent() => const RestartWorkshopState(lifecycle: SessionLifecycleState.reviewing),
      WorkshopRestartedEvent() => const RestartWorkshopState(lifecycle: SessionLifecycleState.restarted),
      _ => state,
    };
  },
);
