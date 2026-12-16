import 'package:fmodel/fmodel.dart';
import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';
import 'errors.dart';
import 'state.dart';

const _g0 = 'The price is proposed. The customer has not answered.', _g1 = 'The customer has accepted the price.';
const _g2 = 'Idris has time.', _w0 = 'Idris starts the repair.', _w1 = 'Rosa opens her list.';
const _t0 = 'Refused: “The customer has not accepted the price.”', _t1 = 'Repair started.';
const _t2 = 'A red warning appears.';
const _stageLifecycles = {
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

final writeRuleDecider = Decider<WriteRuleCommand, WriteRuleState, WorkshopEvent>(
  initialState: const WriteRuleState(),
  decide: (cmd, state) async* {
    // Assumption: lifecycle "session" has no invalid_transition blocks, so non-writingRule states are not rejected.
    final (g, w, t) = (cmd.givenCase.value, cmd.whenAction.value, cmd.thenOutcome.value);
    if (!const {_g0, _g1, _g2}.contains(g) || !const {_w0, _w1}.contains(w) || !const {_t0, _t1, _t2}.contains(t)) {
      throw const InvalidRuleInputError();
    }
    final question = switch ((g, w, t)) {
      (_, _w1, _) => 'To open a list changes nothing. Which action costs money?',
      (_g2, _, _) => 'Which orange note tells you that Idris has time?',
      (_, _, _t2) => 'A color is not a rule. Does the repair start, or not?',
      (_g0, _, _t1) => 'Then Rosa loses 180 euros again. Do you want that?',
      (_g1, _, _t0) => 'The customer said yes. Why do you stop Idris?',
      _ => null,
    };
    if (question != null) {
      yield RuleAttemptRejectedEvent(
        sessionId: cmd.sessionId,
        givenCase: cmd.givenCase,
        whenAction: cmd.whenAction,
        thenOutcome: cmd.thenOutcome,
        eveQuestion: EveQuestion(question),
      );
      return;
    }
    if (g == _g1 && t == _t1) {
      throw const GoodCaseNotRuleError();
    }
    if (g == _g0 && w == _w0 && t == _t0) {
      yield RuleWrittenEvent(
        sessionId: cmd.sessionId,
        givenCase: cmd.givenCase,
        whenAction: cmd.whenAction,
        thenOutcome: cmd.thenOutcome,
      );
      return;
    }
    throw const InvalidRuleInputError();
  },
  evolve: (state, event) => switch (event) {
    WorkshopStartedEvent() => const WriteRuleState(lifecycle: SessionLifecycleState.listening),
    StageFinishedEvent(:final stage) => WriteRuleState(lifecycle: _stageLifecycles[stage.value] ?? state.lifecycle),
    RuleWrittenEvent() ||
    RuleAttemptRejectedEvent() => const WriteRuleState(lifecycle: SessionLifecycleState.writingRule),
    OpenQuestionHungEvent() => const WriteRuleState(lifecycle: SessionLifecycleState.reviewing),
    WorkshopRestartedEvent() => const WriteRuleState(lifecycle: SessionLifecycleState.restarted),
    _ => state,
  },
);
