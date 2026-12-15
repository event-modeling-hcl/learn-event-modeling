import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/wall/repository.dart';
import 'package:test/test.dart';

void main() {
  final sid = SessionId('session-1');

  test('loads only consumed wall events for target sessionId', () async {
    final hung = FactNoteHungEvent(sessionId: sid, factName: FactName('Bike received'), place: Place(1));
    final ans = QuestionAnsweredEvent(
      sessionId: sid,
      questionId: QuestionId('source_of_phone_number'),
      option: Option('o'),
      eveReply: EveReply('r'),
    );
    final stage = StageFinishedEvent(sessionId: sid, stage: Stage('naming_decisions'));
    final g = GivenCase('g'), w = WhenAction('w'), t = ThenOutcome('t');
    final rule = RuleWrittenEvent(sessionId: sid, givenCase: g, whenAction: w, thenOutcome: t);
    final openQ = OpenQuestionHungEvent(sessionId: sid, openQuestion: OpenQuestion('Q?'));
    final ignored = [
      WorkshopStartedEvent(sessionId: sid),
      FactFoundEvent(
        sessionId: sid,
        expert: Expert('R'),
        phrase: Phrase('p'),
        factName: FactName('f'),
      ),
      RuleWrittenEvent(sessionId: SessionId('s2'), givenCase: g, whenAction: w, thenOutcome: t),
    ];
    final store = InMemoryEventStore(
      extractTags: (e) => workshopEventTags(e as WorkshopEvent),
      initialEvents: [...ignored, hung, ans, stage, rule, openQ],
    );
    expect(await WallEphemeralViewRepository(store).fetchEvents(sid).toList(), [hung, ans, stage, rule, openQ]);
  });
}
