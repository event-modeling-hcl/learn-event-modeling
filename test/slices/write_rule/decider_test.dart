import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/slices/write_rule/command.dart';
import 'package:learn_event_modeling/slices/write_rule/decider.dart';
import 'package:learn_event_modeling/slices/write_rule/errors.dart';
import 'package:test/test.dart';
import '../../support/domain/decider_test_dsl.dart';

final _sid = SessionId('session-1'), _g0 = GivenCase('The price is proposed. The customer has not answered.');
final _g1 = GivenCase('The customer has accepted the price.'), _g2 = GivenCase('Idris has time.');
final _w0 = WhenAction('Idris starts the repair.'), _w1 = WhenAction('Rosa opens her list.');
final _t0 = ThenOutcome('Refused: “The customer has not accepted the price.”');
final _t1 = ThenOutcome('Repair started.'), _t2 = ThenOutcome('A red warning appears.');
final _given = <WorkshopEvent>[StageFinishedEvent(sessionId: _sid, stage: Stage('asking_about_rule'))];
WriteRuleCommand _cmd(GivenCase g, WhenAction w, ThenOutcome t) =>
    WriteRuleCommand(sessionId: _sid, givenCase: g, whenAction: w, thenOutcome: t);
RuleAttemptRejectedEvent _rej(GivenCase g, WhenAction w, ThenOutcome t, String q) =>
    RuleAttemptRejectedEvent(sessionId: _sid, givenCase: g, whenAction: w, thenOutcome: t, eveQuestion: EveQuestion(q));

void main() {
  group('happy_path', () {
    test(
      'the_rule_protects_the_money',
      () async => writeRuleDecider.givenEvents(_given).whenCommand(_cmd(_g0, _w0, _t0)).thenEvents([
        RuleWrittenEvent(sessionId: _sid, givenCase: _g0, whenAction: _w0, thenOutcome: _t0),
      ]),
    );
  });
  group('alternative_path', () {
    test(
      'rosa_loses_the_money_again',
      () async => writeRuleDecider.givenEvents(_given).whenCommand(_cmd(_g0, _w0, _t1)).thenEvents([
        _rej(_g0, _w0, _t1, 'Then Rosa loses 180 euros again. Do you want that?'),
      ]),
    );
    test(
      'a_list_changes_nothing',
      () async => writeRuleDecider.givenEvents(_given).whenCommand(_cmd(_g1, _w1, _t1)).thenEvents([
        _rej(_g1, _w1, _t1, 'To open a list changes nothing. Which action costs money?'),
      ]),
    );
    test('remaining_mistake_rules_respect_evaluation_order', () async {
      for (final (g, w, t, q) in [
        (_g2, _w0, _t2, 'Which orange note tells you that Idris has time?'),
        (_g0, _w0, _t2, 'A color is not a rule. Does the repair start, or not?'),
        (_g1, _w0, _t0, 'The customer said yes. Why do you stop Idris?'),
      ]) {
        await writeRuleDecider.givenEvents(_given).whenCommand(_cmd(g, w, t)).thenEvents([_rej(g, w, t, q)]);
      }
    });
  });
  group('refused_input', () {
    test(
      'the_good_case_is_not_the_rule',
      () async => writeRuleDecider
          .givenEvents(_given)
          .whenCommand(_cmd(_g1, _w0, _t1))
          .thenError(
            isA<GoodCaseNotRuleError>().having(
              (e) => e.message,
              'message',
              'This is true, and it is the good case. Which case protects the money?',
            ),
          ),
    );
    test(
      'rejects_unknown_rule_option',
      () async => writeRuleDecider
          .givenEvents(_given)
          .whenCommand(_cmd(GivenCase('Unknown'), _w0, _t0))
          .thenError(isA<InvalidRuleInputError>()),
    );
  });
  group('property_laws', () {
    // @requires state == fold(initialState, given)
    // @ensures decide(command, state) emits expected events deterministically
    test('decide_after_fold_is_deterministic', () async {
      final state = _given.fold(writeRuleDecider.initialState, writeRuleDecider.evolve);
      final first = await writeRuleDecider.decide(_cmd(_g0, _w0, _t0), state).toList();
      expect(first, [RuleWrittenEvent(sessionId: _sid, givenCase: _g0, whenAction: _w0, thenOutcome: _t0)]);
      expect(await writeRuleDecider.decide(_cmd(_g0, _w0, _t0), state).toList(), first);
    });
    // @ensures fold(s0, a ++ b) == fold(fold(s0, a), b)
    test('fold_preserves_order', () {
      for (final (a, b) in [
        (const <WorkshopEvent>[], _given),
        (_given, [RuleWrittenEvent(sessionId: _sid, givenCase: _g0, whenAction: _w0, thenOutcome: _t0)]),
      ]) {
        final whole = [...a, ...b].fold(writeRuleDecider.initialState, writeRuleDecider.evolve);
        expect(b.fold(a.fold(writeRuleDecider.initialState, writeRuleDecider.evolve), writeRuleDecider.evolve), whole);
      }
    });
  });
}
