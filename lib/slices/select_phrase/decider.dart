import 'package:fmodel/fmodel.dart';
import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';
import 'errors.dart';
import 'state.dart';

const _factPhrases = <(String, String), String>{
  ('rosa', 'I receive the bike'): 'Bike received',
  ('rosa', 'the customer accepts the price'): 'Price accepted',
  ('rosa', 'I give the bike back'): 'Bike returned',
  ('idris', 'I tell the customer the price'): 'Price proposed',
  ('idris', 'I start the repair'): 'Repair started',
  ('idris', 'I finish it'): 'Repair finished',
};

const _struckPhrases = <(String, String), String>{
  ('rosa', 'is often in a hurry'): 'A mood is real, but the shop does not record it. What changes in the shop?',
  ('rosa', 'I look into my book'): 'What is different after a look into a book?',
  ('idris', 'I put on my gloves'): 'Does Rosa ask about this next week?',
  ('idris', 'screen turns green'): 'A color is how it looks. What happened in the shop?',
};

const _nextAfterStage = <String, SessionLifecycleState>{
  'listening': SessionLifecycleState.ordering,
  'ordering': SessionLifecycleState.namingDecisions,
  'naming_decisions': SessionLifecycleState.findingInformation,
  'asking_about_rule': SessionLifecycleState.writingRule,
  'finding_information': SessionLifecycleState.askingAboutRule,
  'writing_rule': SessionLifecycleState.learningAutomations,
  'learning_automations': SessionLifecycleState.askingAboutOpenQuestion,
  'reviewing': SessionLifecycleState.finished,
  'finished': SessionLifecycleState.iterationTwo,
  'iteration_two': SessionLifecycleState.iterationThree,
  'iteration_three': SessionLifecycleState.completed,
};

// Assumption: no invalid_transition exists on select_phrase in spec/eve_workshop.em.hcl.
final selectPhraseDecider = Decider<SelectPhraseCommand, SelectPhraseState, WorkshopEvent>(
  initialState: const SelectPhraseState(),
  decide: (cmd, state) async* {
    final key = (cmd.expert.value, cmd.phrase.value);
    if (state.selectedPhrases.contains(key)) throw PhraseAlreadySelectedError(cmd.expert, cmd.phrase);
    if (_factPhrases[key] case final fact?) {
      yield FactFoundEvent(sessionId: cmd.sessionId, expert: cmd.expert, phrase: cmd.phrase, factName: FactName(fact));
    } else if (_struckPhrases[key] case final q?) {
      yield PhraseStruckEvent(
        sessionId: cmd.sessionId,
        expert: cmd.expert,
        phrase: cmd.phrase,
        eveQuestion: EveQuestion(q),
      );
    } else {
      throw UnknownPhraseError(cmd.expert, cmd.phrase);
    }
  },
  evolve: (state, event) => switch (event) {
    WorkshopStartedEvent() => SelectPhraseState(
      lifecycle: SessionLifecycleState.listening,
      selectedPhrases: state.selectedPhrases,
    ),
    FactFoundEvent(:final expert, :final phrase) ||
    PhraseStruckEvent(:final expert, :final phrase) => SelectPhraseState(
      lifecycle: SessionLifecycleState.listening,
      selectedPhrases: {...state.selectedPhrases, (expert.value, phrase.value)},
    ),
    StageFinishedEvent(:final stage) => SelectPhraseState(
      lifecycle: _nextAfterStage[stage.value] ?? state.lifecycle,
      selectedPhrases: state.selectedPhrases,
    ),
    WorkshopRestartedEvent() => const SelectPhraseState(lifecycle: SessionLifecycleState.restarted),
    _ => state,
  },
);
