import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';
import 'errors.dart';
import 'state.dart';

const _factSpecs = <String, ({int place, String? early, String? late})>{
  'Bike received': (place: 1, early: null, late: 'What can happen in the shop before the bike is there?'),
  'Price proposed': (
    place: 2,
    early: 'Can Idris tell a price before the bike is in the shop?',
    late: 'What does the customer accept if there is no price yet?',
  ),
  'Price accepted': (
    place: 3,
    early: 'Can a customer accept a price that nobody proposed?',
    late: 'May Idris repair the bike before this?',
  ),
  'Repair started': (
    place: 4,
    early: 'What must the customer say before the repair starts?',
    late: 'What does Idris finish if he did not start?',
  ),
  'Repair finished': (
    place: 5,
    early: 'Can a repair finish before it starts?',
    late: 'Is the bike still in the shop after its return?',
  ),
  'Bike returned': (place: 6, early: 'Is the repair finished at this point?', late: null),
};

const _stageAfter = <String, SessionLifecycleState>{
  'listening': SessionLifecycleState.ordering,
  'ordering': SessionLifecycleState.namingDecisions,
  'naming_decisions': SessionLifecycleState.findingInformation,
  'finding_information': SessionLifecycleState.askingAboutRule,
  'asking_about_rule': SessionLifecycleState.writingRule,
  'writing_rule': SessionLifecycleState.learningAutomations,
  'learning_automations': SessionLifecycleState.askingAboutOpenQuestion,
  'asking_about_open_question': SessionLifecycleState.writingOpenQuestion,
  'reviewing': SessionLifecycleState.finished,
  'finished': SessionLifecycleState.iterationTwo,
  'iteration_two': SessionLifecycleState.iterationThree,
  'iteration_three': SessionLifecycleState.completed,
};

final hangFactNoteDecider = Decider<HangFactNoteCommand, HangFactNoteState, WorkshopEvent>(
  initialState: const HangFactNoteState(),
  decide: (command, state) async* {
    // Assumption: lifecycle "session" has no invalid_transition for hang_fact_note, so no lifecycle rejection runs.
    final factName = command.factName;
    if (factName == null) throw const NoNoteInHandError();
    final spec = _factSpecs[factName.value];
    if (spec == null) throw ArgumentError.value(factName.value, 'factName', 'Unknown fact name');
    if (command.place.value == spec.place) {
      yield FactNoteHungEvent(sessionId: command.sessionId, factName: factName, place: command.place);
      return;
    }
    final question = command.place.value < spec.place ? spec.early : spec.late;
    if (question == null) throw ArgumentError.value(command.place.value, 'place', 'Invalid place for fact');
    yield FactNoteMisplacedEvent(
      sessionId: command.sessionId,
      factName: factName,
      place: command.place,
      eveQuestion: EveQuestion(question),
    );
  },
  evolve: (state, event) {
    HangFactNoteState st(SessionLifecycleState l) => HangFactNoteState(lifecycle: l);
    return switch (event) {
      WorkshopStartedEvent() || FactFoundEvent() || PhraseStruckEvent() => st(SessionLifecycleState.listening),
      StageFinishedEvent(:final stage) => HangFactNoteState(lifecycle: _stageAfter[stage.value] ?? state.lifecycle),
      FactNoteHungEvent() || FactNoteMisplacedEvent() => st(SessionLifecycleState.ordering),
      RuleWrittenEvent() || RuleAttemptRejectedEvent() => st(SessionLifecycleState.writingRule),
      OpenQuestionHungEvent() => st(SessionLifecycleState.reviewing),
      WorkshopRestartedEvent() => st(SessionLifecycleState.restarted),
      _ => state,
    };
  },
);
