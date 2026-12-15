import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/composition/vertical_slice.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/hang_open_question/handler.dart';
import 'package:learn_event_modeling/slices/hang_open_question/module.dart';
import 'package:test/test.dart';

void main() {
  test('HangOpenQuestionSlice registers route, serialization, and handles valid and invalid requests', () async {
    final store = InMemoryEventStore(extractTags: (e) => workshopEventTags(e as WorkshopEvent));
    final api = ApiRegistry();
    final serialization = SerializationRegistry();
    const slice = HangOpenQuestionSlice();
    expect(slice.name, 'hang_open_question');
    slice.registerApi(api, AppContext(eventStore: store));
    slice.registerSerialization(serialization);
    final route = api.routes[HangOpenQuestionHandler.route]!;
    final sid = SessionId('session-1');
    final ok = await route({'sessionId': 'session-1', 'openQuestion': '  Custom question?  '}) as Map;
    expect(ok['ok'], isTrue);
    final expected = OpenQuestionHungEvent(sessionId: sid, openQuestion: OpenQuestion('Custom question?'));
    expect(store.events, [expected]);
    final codec = serialization.codecs['OpenQuestionHungEvent']!;
    expect(codec.decode(codec.encode(expected)), expected);
    expect((await route({'sessionId': '', 'openQuestion': 'x'}) as Map)['ok'], isFalse);
    expect((await route({'sessionId': 'session-1'}) as Map)['ok'], isFalse);
    expect(store.events, hasLength(1));
  });
}
