import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/slices/hang_open_question/command.dart';
import 'package:learn_event_modeling/slices/hang_open_question/decider.dart';
import 'package:learn_event_modeling/slices/hang_open_question/state.dart';
import 'package:test/test.dart';

import '../../support/domain/decider_test_dsl.dart';

void main() {
  final d = hangOpenQuestionDecider;
  final s = SessionId('session-1');
  final given = [StageFinishedEvent(sessionId: s, stage: Stage('asking_about_open_question'))];
  HangOpenQuestionCommand cmd(String q) => HangOpenQuestionCommand(sessionId: s, openQuestion: OpenQuestion(q));
  OpenQuestionHungEvent hung(String q) => OpenQuestionHungEvent(sessionId: s, openQuestion: OpenQuestion(q));
  const qRaw = '  Does a customer who says no pay for the check?  ';
  const qTrim = 'Does a customer who says no pay for the check?';
  const qDefault = 'What happens when the customer declines the price?';
  final cases = [
    (cmd(qRaw), [hung(qTrim)]),
    (cmd(''), [hung(qDefault)]),
  ];

  group('happy_path', () {
    test('the_question_in_own_words', () => d.givenEvents(given).whenCommand(cases[0].$1).thenEvents(cases[0].$2));
  });

  group('variant', () {
    test(
      'an_empty_note_keeps_the_first_question',
      () => d.givenEvents(given).whenCommand(cases[1].$1).thenEvents(cases[1].$2),
    );
    test('truncates_open_question_after_180_characters', () async {
      final longCmd = cmd('  ${'a' * 190}  ');
      await d.givenEvents(given).whenCommand(longCmd).thenEvents([hung('a' * 180)]);
      await d
          .givenState(const HangOpenQuestionState(lifecycle: SessionLifecycleState.writingOpenQuestion))
          .whenCommand(longCmd)
          .thenState(const HangOpenQuestionState(lifecycle: SessionLifecycleState.reviewing));
    });
  });

  group('property_laws', () {
    // @requires state == fold(initialState, given)
    // @ensures decide(command, state) emits then
    test('decide after fold yields then events deterministically', () async {
      for (final (c, expected) in cases) {
        final state = given.fold(d.initialState, d.evolve);
        final first = await d.decide(c, state).toList();
        expect(first, expected);
        expect(await d.decide(c, state).toList(), first);
      }
    });

    // @ensures fold(s0, a ++ b) == fold(fold(s0, a), b)
    test('fold preserves order', () {
      final events = [WorkshopStartedEvent(sessionId: s), ...given, hung(qTrim), WorkshopRestartedEvent(sessionId: s)];
      for (var i = 0; i <= events.length; i++) {
        final a = events.sublist(0, i), b = events.sublist(i);
        final whole = [...a, ...b].fold(d.initialState, d.evolve);
        expect(b.fold(a.fold(d.initialState, d.evolve), d.evolve), whole);
      }
    });
  });
}
