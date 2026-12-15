import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/slices/select_phrase/command.dart';
import 'package:learn_event_modeling/slices/select_phrase/decider.dart';
import 'package:learn_event_modeling/slices/select_phrase/errors.dart';
import 'package:test/test.dart';
import '../../support/domain/decider_test_dsl.dart';

void main() {
  final sid = SessionId('session-1');
  final started = WorkshopStartedEvent(sessionId: sid);
  SelectPhraseCommand cmd(String e, String p) =>
      SelectPhraseCommand(sessionId: sid, expert: Expert(e), phrase: Phrase(p));
  FactFoundEvent fact(String e, String p, String f) =>
      FactFoundEvent(sessionId: sid, expert: Expert(e), phrase: Phrase(p), factName: FactName(f));
  PhraseStruckEvent struck(String e, String p, String q) =>
      PhraseStruckEvent(sessionId: sid, expert: Expert(e), phrase: Phrase(p), eveQuestion: EveQuestion(q));
  final bikeFound = fact('rosa', 'I receive the bike', 'Bike received');
  final moodStruck = struck(
    'rosa',
    'is often in a hurry',
    'A mood is real, but the shop does not record it. What changes in the shop?',
  );
  group('happy_path', () {
    test(
      'a_phrase_tells_a_fact',
      () async => selectPhraseDecider.givenEvents([started]).whenCommand(cmd('rosa', 'I receive the bike')).thenEvents([
        bikeFound,
      ]),
    );
  });
  group('alternative_path', () {
    test(
      'a_mood_is_not_a_fact',
      () async => selectPhraseDecider.givenEvents([started]).whenCommand(cmd('rosa', 'is often in a hurry')).thenEvents(
        [moodStruck],
      ),
    );
    test(
      'a_color_is_not_a_fact',
      () async => selectPhraseDecider.givenEvents([started]).whenCommand(cmd('idris', 'screen turns green')).thenEvents(
        [struck('idris', 'screen turns green', 'A color is how it looks. What happened in the shop?')],
      ),
    );
  });
  test('rejects duplicate and unknown phrases', () async {
    await selectPhraseDecider
        .givenEvents([started, bikeFound])
        .whenCommand(cmd('rosa', 'I receive the bike'))
        .thenError(isA<PhraseAlreadySelectedError>());
    await selectPhraseDecider
        .givenEvents([started])
        .whenCommand(cmd('rosa', 'unknown'))
        .thenError(isA<UnknownPhraseError>());
  });
  // @requires state == fold(initialState, given)
  // @ensures decide(command, state) emits expected events deterministically
  test('decide after fold yields deterministic then events', () async {
    final state = [started].fold(selectPhraseDecider.initialState, selectPhraseDecider.evolve);
    final first = await selectPhraseDecider.decide(cmd('rosa', 'I receive the bike'), state).toList();
    expect(first, [bikeFound]);
    expect(await selectPhraseDecider.decide(cmd('rosa', 'I receive the bike'), state).toList(), first);
  });
  // @ensures fold(s0, a ++ b) == fold(fold(s0, a), b)
  test('fold preserves order', () {
    final events = <WorkshopEvent>[
      started,
      bikeFound,
      moodStruck,
      StageFinishedEvent(sessionId: sid, stage: Stage('listening')),
      WorkshopRestartedEvent(sessionId: sid),
    ];
    final whole = events.fold(selectPhraseDecider.initialState, selectPhraseDecider.evolve);
    for (var i = 0; i <= events.length; i++) {
      final left = events.sublist(0, i).fold(selectPhraseDecider.initialState, selectPhraseDecider.evolve);
      expect(events.sublist(i).fold(left, selectPhraseDecider.evolve), whole);
    }
  });
}
