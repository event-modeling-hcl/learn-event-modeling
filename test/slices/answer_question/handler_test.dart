import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/composition/vertical_slice.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/answer_question/module.dart';
import 'package:test/test.dart';

void main() {
  test('AnswerQuestionSlice registers serialization, route, and handles commands', () async {
    final store = InMemoryEventStore(extractTags: (e) => workshopEventTags(e as WorkshopEvent));
    final (api, ser) = (ApiRegistry(), SerializationRegistry());
    const slice = AnswerQuestionSlice();
    expect(slice.name, 'answer_question');
    slice.registerSerialization(ser);
    expect(ser.codecs.keys, containsAll(['QuestionAnsweredEvent', 'AnswerMissedEvent']));
    slice.registerApi(api, AppContext(eventStore: store));
    final route = api.routes['command:answer_question']!;
    Future<Map<String, Object?>> call(String s, String o) async =>
        (await route({'sessionId': s, 'questionId': 'review_order', 'option': o}))! as Map<String, Object?>;
    expect((await call('s1', 'Reminder sent'))['ok'], isTrue);
    expect((await call('s1', 'Reminder sent'))['error'], 'OptionAlreadyStruckError');
    expect((await call('s1', 'Invoice sent'))['ok'], isTrue);
    expect((await call('', 'Invoice sent'))['error'], 'InvalidInput');
  });
}
