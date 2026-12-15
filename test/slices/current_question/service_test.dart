import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/current_question/repository.dart';
import 'package:learn_event_modeling/slices/current_question/service.dart';
import 'package:learn_event_modeling/slices/current_question/state.dart';
import 'package:learn_event_modeling/slices/current_question/view.dart';
import 'package:test/test.dart';

import '../../support/application/view_test_dsl.dart';

void main() {
  final sid = SessionId('session-1');
  final orderingFinished = StageFinishedEvent(sessionId: sid, stage: Stage('ordering'));
  List<({String tag, String value})> tags(Object event) => workshopEventTags(event as WorkshopEvent);

  test('queries current question through ephemeral repository and service', () async {
    final store = InMemoryEventStore(extractTags: tags, initialEvents: [orderingFinished]);
    final expected = CurrentQuestionState(questionId: QuestionId('decision_for_bike_received'));
    await currentQuestionView
        .givenEphemeralRepository(CurrentQuestionEphemeralViewRepository(store))
        .whenQuery(sid)
        .thenState(expected);
    expect(await CurrentQuestionService(eventStore: store).query(sid), expected);
  });
}
