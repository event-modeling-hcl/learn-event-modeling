import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/slices/answer_question/command.dart';
import 'package:learn_event_modeling/slices/answer_question/decider.dart';
import 'package:learn_event_modeling/slices/answer_question/errors.dart';
import 'package:test/test.dart';
import '../../support/domain/decider_test_dsl.dart';

final _s1 = SessionId('session-1');
final _d = answerQuestionDecider;
AnswerQuestionCommand _cmd(String q, String o) =>
    AnswerQuestionCommand(sessionId: _s1, questionId: QuestionId(q), option: Option(o));
QuestionAnsweredEvent _ok(String q, String o, String r) =>
    QuestionAnsweredEvent(sessionId: _s1, questionId: QuestionId(q), option: Option(o), eveReply: EveReply(r));
AnswerMissedEvent _miss(String q, String o, String t, String eq) => AnswerMissedEvent(
  sessionId: _s1,
  questionId: QuestionId(q),
  option: Option(o),
  topic: Topic(t),
  eveQuestion: EveQuestion(eq),
);
StageFinishedEvent _stage(String s) => StageFinishedEvent(sessionId: _s1, stage: Stage(s));

void main() {
  group('happy_path', () {
    test('the_decision_before_the_fact', () async {
      const r = 'Yes. It is an order in the present. The fact is in the past.';
      await _d
          .givenEvents([_stage('ordering')])
          .whenCommand(_cmd('decision_for_bike_received', 'Receive the bike'))
          .thenEvents([_ok('decision_for_bike_received', 'Receive the bike', r)]);
    });
    test('the_phone_number_starts_in_a_fact', () async {
      const o = 'Rosa writes the number down when she receives the bike';
      const r =
          'Yes. A list shows only what a fact holds. '
          'Now the fact Bike received holds the phone number, and the list is complete.';
      await _d.givenEvents([_stage('naming_decisions')]).whenCommand(_cmd('source_of_phone_number', o)).thenEvents([
        _ok('source_of_phone_number', o, r),
      ]);
    });
  });
  group('alternative_path', () {
    test('a_form_decides_nothing', () async {
      const q = 'decision_for_bike_received';
      await _d.givenEvents([_stage('ordering')]).whenCommand(_cmd(q, 'Open the form')).thenEvents([
        _miss(q, 'Open the form', 'command', 'Is anything decided when a form opens?'),
      ]);
    });
    test('a_guess_looks_like_a_fact', () async {
      const o = 'The customer pays 20 euros for the check';
      const eq = 'Who said 20 euros? A guess on the wall looks like a fact.';
      await _d.givenEvents([_stage('writing_rule')]).whenCommand(_cmd('customer_declines_price', o)).thenEvents([
        _miss('customer_declines_price', o, 'open_question', eq),
      ]);
    });
  });
  group('preconditions_and_review', () {
    test('rejects struck/unknown options and answers review question', () async {
      final m = _miss('review_fact', 'Calendar opened', 'review', 'What is different in the practice after that?');
      await _d
          .givenEvents([m])
          .whenCommand(_cmd('review_fact', 'Calendar opened'))
          .thenError(isA<OptionAlreadyStruckError>());
      await _d
          .givenEvents(const [])
          .whenCommand(_cmd('unknown_q', 'nope'))
          .thenError(isA<UnknownQuestionOptionError>());
      const r = 'Yes. It happened, and it matters to the practice.';
      await _d.givenEvents(const []).whenCommand(_cmd('review_fact', 'Appointment canceled')).thenEvents([
        _ok('review_fact', 'Appointment canceled', r),
      ]);
    });

    test('handles automation, translation, and iteration 2-3 questions', () async {
      await _d
          .givenEvents(const [])
          .whenCommand(_cmd('automation_for_quote', 'A todo list feeds a processor gear, which sends a command'))
          .thenEvents([
            _ok(
              'automation_for_quote',
              'A todo list feeds a processor gear, which sends a command',
              'Yes. Price proposed updates the todo list Quotes to send. '
                  'The Quote sender gear reads it and runs Send price quote, producing Quote sent.',
            ),
          ]);
      await _d
          .givenEvents(const [])
          .whenCommand(
            _cmd('translation_for_payment', 'Store the external gateway payload directly inside the shop read models'),
          )
          .thenEvents([
            _miss(
              'translation_for_payment',
              'Store the external gateway payload directly inside the shop read models',
              'translation',
              'What happens to your shop views when the card terminal changes its JSON format?',
            ),
          ]);
      for (final (q, opt) in const [
        (
          'translation_for_payment',
          'External event fills a read model, then a translating automation runs Record payment',
        ),
        ('iter2_information_completeness', 'No — Bike received already recorded problem in the Event Store'),
        ('iter2_bounded_slice', 'Only the price_to_accept slice — zero other slices change'),
        ('iter3_delete_slice', 'Delete the slice folder; historical quote_sent events stay in the Event Store'),
        ('iter3_add_decline', 'Add two new isolated slice folders reading existing events from the Event Store'),
      ]) {
        final events = await _d.decide(_cmd(q, opt), _d.initialState).toList();
        expect(events, hasLength(1));
        expect(events.single, isA<QuestionAnsweredEvent>());
      }
    });
  });
  group('property_laws', () {
    // @requires state == fold(initialState, given)
    // @ensures decide(command, state) emits then
    test('decide after fold is deterministic', () async {
      final (o, eq) = ('Invoice paid', 'What does the customer pay?');
      const r = 'Yes. Each later event needs this one.';
      final s = [_stage('ordering')].fold(_d.initialState, _d.evolve);
      final first = await _d.decide(_cmd('review_order', 'Invoice sent'), s).toList();
      expect(first, [_ok('review_order', 'Invoice sent', r)]);
      expect(await _d.decide(_cmd('review_order', 'Invoice sent'), s).toList(), first);
      expect(await _d.decide(_cmd('review_order', o), s).toList(), [_miss('review_order', o, 'review', eq)]);
    });
    // @ensures fold(s0, a ++ b) == fold(fold(s0, a), b)
    test('fold preserves order', () {
      final m1 = _miss('review_order', 'Reminder sent', 'review', 'What does a reminder remind of?');
      final m2 = _miss('review_order', 'Invoice paid', 'review', 'What does the customer pay?');
      expect([m2].fold([m1].fold(_d.initialState, _d.evolve), _d.evolve), [m1, m2].fold(_d.initialState, _d.evolve));
    });
  });
}
