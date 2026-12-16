import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';
import 'state.dart';

/// The text without leading and trailing spaces, cut after 180 characters. An empty text becomes “What happens when the customer declines the price?”.
OpenQuestion normalizeOpenQuestion(OpenQuestion raw) {
  final trimmed = raw.value.trim();
  if (trimmed.isEmpty) {
    return OpenQuestion('What happens when the customer declines the price?');
  }
  return OpenQuestion(trimmed.length > 180 ? trimmed.substring(0, 180) : trimmed);
}

final hangOpenQuestionDecider = Decider<HangOpenQuestionCommand, HangOpenQuestionState, WorkshopEvent>(
  initialState: const HangOpenQuestionState(),
  decide: (command, state) async* {
    yield OpenQuestionHungEvent(
      sessionId: command.sessionId,
      openQuestion: normalizeOpenQuestion(command.openQuestion),
    );
  },
  evolve: (state, event) => switch (event) {
    WorkshopStartedEvent() => const HangOpenQuestionState(lifecycle: SessionLifecycleState.listening),
    StageFinishedEvent(:final stage) => switch (stage.value) {
      'listening' => const HangOpenQuestionState(lifecycle: SessionLifecycleState.ordering),
      'ordering' => const HangOpenQuestionState(lifecycle: SessionLifecycleState.namingDecisions),
      'naming_decisions' => const HangOpenQuestionState(lifecycle: SessionLifecycleState.findingInformation),
      'finding_information' => const HangOpenQuestionState(lifecycle: SessionLifecycleState.askingAboutRule),
      'asking_about_rule' => const HangOpenQuestionState(lifecycle: SessionLifecycleState.writingRule),
      'writing_rule' => const HangOpenQuestionState(lifecycle: SessionLifecycleState.learningAutomations),
      'learning_automations' => const HangOpenQuestionState(lifecycle: SessionLifecycleState.askingAboutOpenQuestion),
      'asking_about_open_question' => const HangOpenQuestionState(lifecycle: SessionLifecycleState.writingOpenQuestion),
      'reviewing' => const HangOpenQuestionState(lifecycle: SessionLifecycleState.finished),
      'finished' => const HangOpenQuestionState(lifecycle: SessionLifecycleState.iterationTwo),
      'iteration_two' => const HangOpenQuestionState(lifecycle: SessionLifecycleState.iterationThree),
      'iteration_three' => const HangOpenQuestionState(lifecycle: SessionLifecycleState.completed),
      _ => state,
    },
    OpenQuestionHungEvent() => const HangOpenQuestionState(lifecycle: SessionLifecycleState.reviewing),
    WorkshopRestartedEvent() => const HangOpenQuestionState(lifecycle: SessionLifecycleState.restarted),
    _ => state,
  },
);
