import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:test/test.dart';

List<WorkshopEvent> sampleWorkshopEvents() {
  final sessionId = SessionId('session-1');
  return [
    WorkshopStartedEvent(sessionId: sessionId),
    FactFoundEvent(
      sessionId: sessionId,
      expert: Expert('rosa'),
      phrase: Phrase('I receive the bike'),
      factName: FactName('Bike received'),
    ),
    PhraseStruckEvent(
      sessionId: sessionId,
      expert: Expert('rosa'),
      phrase: Phrase('is often in a hurry'),
      eveQuestion: EveQuestion('A mood is real, but the shop does not record it. What changes in the shop?'),
    ),
    StageFinishedEvent(sessionId: sessionId, stage: Stage('listening')),
    FactNoteHungEvent(sessionId: sessionId, factName: FactName('Bike received'), place: Place(1)),
    FactNoteMisplacedEvent(
      sessionId: sessionId,
      factName: FactName('Price accepted'),
      place: Place(1),
      eveQuestion: EveQuestion('Can a customer accept a price that nobody proposed?'),
    ),
    QuestionAnsweredEvent(
      sessionId: sessionId,
      questionId: QuestionId('decision_for_bike_received'),
      option: Option('Receive the bike'),
      eveReply: EveReply('Yes. It is an order in the present. The fact is in the past.'),
    ),
    AnswerMissedEvent(
      sessionId: sessionId,
      questionId: QuestionId('decision_for_bike_received'),
      option: Option('Open the form'),
      topic: Topic('command'),
      eveQuestion: EveQuestion('Is anything decided when a form opens?'),
    ),
    RuleWrittenEvent(
      sessionId: sessionId,
      givenCase: GivenCase('The price is proposed. The customer has not answered.'),
      whenAction: WhenAction('Idris starts the repair.'),
      thenOutcome: ThenOutcome('Refused: “The customer has not accepted the price.”'),
    ),
    RuleAttemptRejectedEvent(
      sessionId: sessionId,
      givenCase: GivenCase('The price is proposed. The customer has not answered.'),
      whenAction: WhenAction('Idris starts the repair.'),
      thenOutcome: ThenOutcome('Repair started.'),
      eveQuestion: EveQuestion('Then Rosa loses 180 euros again. Do you want that?'),
    ),
    OpenQuestionHungEvent(
      sessionId: sessionId,
      openQuestion: OpenQuestion('What happens when the customer declines the price?'),
    ),
    WorkshopRestartedEvent(sessionId: sessionId),
  ];
}

void main() {
  group('workshop bounded context', () {
    // @ensures decode(encode(e)) == e
    test('WorkshopEvent codec - round trip', () {
      for (final event in sampleWorkshopEvents()) {
        // Given
        final encoded = encodeWorkshopEvent(event);

        // When
        final decoded = decodeWorkshopEvent(encoded);

        // Then
        expect(decoded, event);
      }
    });

    test('workshopEventTags extracts sessionId tag for every event', () {
      for (final event in sampleWorkshopEvents()) {
        expect(workshopEventTags(event), [(tag: 'sessionId', value: 'session-1')]);
      }
    });

    test('SessionId rejects empty string', () {
      expect(() => SessionId(''), throwsArgumentError);
    });
  });
}
