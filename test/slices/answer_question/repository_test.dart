import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/answer_question/command.dart';
import 'package:learn_event_modeling/slices/answer_question/decider.dart';
import 'package:learn_event_modeling/slices/answer_question/errors.dart';
import 'package:learn_event_modeling/slices/answer_question/repository.dart';
import 'package:test/test.dart';
import '../../support/application/decider_test_event_sourced_dsl.dart';

void main() {
  test('repository loads AnswerMissedEvent per session and persists emitted events', () async {
    final (s1, s2) = (SessionId('session-1'), SessionId('session-2'));
    AnswerQuestionCommand cmd(String o) =>
        AnswerQuestionCommand(sessionId: s1, questionId: QuestionId('review_order'), option: Option(o));
    AnswerMissedEvent miss(SessionId s, String o, String eq) => AnswerMissedEvent(
      sessionId: s,
      questionId: QuestionId('review_order'),
      option: Option(o),
      topic: Topic('review'),
      eveQuestion: EveQuestion(eq),
    );
    final store = InMemoryEventStore(
      extractTags: (e) => workshopEventTags(e as WorkshopEvent),
      initialEvents: [
        StageFinishedEvent(sessionId: s1, stage: Stage('ordering')),
        miss(s1, 'Reminder sent', 'What does a reminder remind of?'),
        miss(s2, 'Invoice paid', 'What does the customer pay?'),
      ],
    );
    final repo = AnswerQuestionEventRepository(store);
    await answerQuestionDecider
        .givenEventRepository(repo)
        .whenCommand(cmd('Reminder sent'))
        .thenError(isA<OptionAlreadyStruckError>());
    await answerQuestionDecider.givenEventRepository(repo).whenCommand(cmd('Invoice sent')).thenEvents([
      QuestionAnsweredEvent(
        sessionId: s1,
        questionId: QuestionId('review_order'),
        option: Option('Invoice sent'),
        eveReply: EveReply('Yes. Each later event needs this one.'),
      ),
    ]);
    expect(store.events, hasLength(4));
  });
}
