import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import 'state.dart';

const _allSteps = ['Listen', 'Order', 'Decisions', 'Information', 'Rule', 'Open question', 'Review'];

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
      'writing_rule' || 'asking_about_open_question' => _progress('Open question', 5),
      'reviewing' => _progress('Review', 7),
      _ => state,
    },
    OpenQuestionHungEvent() => _progress('Review', 6),
    _ => state,
  },
);
