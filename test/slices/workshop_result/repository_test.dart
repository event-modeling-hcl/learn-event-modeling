import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/workshop_result/repository.dart';
import 'package:test/test.dart';

void main() {
  test('loads only consumed workshop_result events for target sessionId', () async {
    final s1 = SessionId('session-1');
    final s2 = SessionId('session-2');
    final q = EveQuestion('q');
    final struck = PhraseStruckEvent(sessionId: s1, expert: Expert('Rosa'), phrase: Phrase('p'), eveQuestion: q);
    final misplaced = FactNoteMisplacedEvent(sessionId: s1, factName: FactName('f'), place: Place(1), eveQuestion: q);
    final missed = AnswerMissedEvent(
      sessionId: s1,
      questionId: QuestionId('q1'),
      option: Option('o'),
      topic: Topic('information'),
      eveQuestion: q,
    );
    final rejected = RuleAttemptRejectedEvent(
      sessionId: s1,
      givenCase: GivenCase('g'),
      whenAction: WhenAction('w'),
      thenOutcome: ThenOutcome('t'),
      eveQuestion: q,
    );
    final hung = OpenQuestionHungEvent(sessionId: s1, openQuestion: OpenQuestion('Open?'));
    final finished = StageFinishedEvent(sessionId: s1, stage: Stage('reviewing'));
    final store = InMemoryEventStore(
      extractTags: (event) => workshopEventTags(event as WorkshopEvent),
      initialEvents: [
        WorkshopStartedEvent(sessionId: s1),
        FactFoundEvent(sessionId: s1, expert: Expert('Rosa'), phrase: Phrase('p'), factName: FactName('f')),
        StageFinishedEvent(sessionId: s2, stage: Stage('reviewing')),
        struck,
        misplaced,
        missed,
        rejected,
        hung,
        finished,
      ],
    );
    expect(await WorkshopResultEphemeralViewRepository(store).fetchEvents(s1).toList(), [
      struck,
      misplaced,
      missed,
      rejected,
      hung,
      finished,
    ]);
  });
}
