import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import 'state.dart';

const _allSteps = [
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
];

WorkshopProgressState _progress(String currentStep, int doneCount) => WorkshopProgressState(
  currentStep: StepName(currentStep),
  doneSteps: List<StepName>.unmodifiable([for (var i = 0; i < doneCount; i++) StepName(_allSteps[i])]),
);

// Assumption: unrecognized stage values in StageFinishedEvent leave state unchanged.
final workshopProgressView = View<WorkshopProgressState, WorkshopEvent>(
  initialState: _progress('Listen', 0),
  evolve: (state, event) => switch (event) {
    WorkshopStartedEvent() => _progress('Listen', 0),
    StageFinishedEvent(:final stage) => switch (stage.value) {
      'listening' => _progress('Order', 1),
      'ordering' => _progress('Decisions', 2),
      'naming_decisions' => _progress('Information', 3),
      'finding_information' || 'asking_about_rule' => _progress('Rule', 4),
      'writing_rule' => _progress('Automations', 5),
      'learning_automations' || 'asking_about_open_question' => _progress('Open question', 6),
      'reviewing' => _progress('Review', 8),
      'finished' => _progress('Iter 2', 8),
      'iteration_two' => _progress('Iter 3', 9),
      'iteration_three' => _progress('Iter 3', 10),
      _ => state,
    },
    OpenQuestionHungEvent() => _progress('Review', 7),
    _ => state,
  },
);
