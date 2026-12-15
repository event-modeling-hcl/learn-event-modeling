import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/composition/vertical_slice.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/continue_workshop/module.dart';
import 'package:test/test.dart';

void main() {
  test('ContinueWorkshopSlice registers route and codec and handles commands', () async {
    final s1 = SessionId('session-1');
    final store = InMemoryEventStore(
      extractTags: (event) => workshopEventTags(event as WorkshopEvent),
      initialEvents: [WorkshopStartedEvent(sessionId: s1)],
    );
    const slice = ContinueWorkshopSlice();
    final api = ApiRegistry();
    final codecs = SerializationRegistry();
    slice.registerApi(api, AppContext(eventStore: store));
    slice.registerSerialization(codecs);

    expect(slice.name, 'continue_workshop');
    final stageEvent = StageFinishedEvent(sessionId: s1, stage: Stage('listening'));
    final codec = codecs.codecs['StageFinishedEvent']!;
    expect(codec.decode(codec.encode(stageEvent)), stageEvent);

    final handler = api.routes['command:continue_workshop']!;
    expect(await handler({'sessionId': 'session-1'}), {
      'ok': true,
      'events': [
        {'type': 'StageFinishedEvent', 'sessionId': 'session-1', 'stage': 'listening'},
      ],
    });
    expect(await handler({}), {'ok': false, 'error': 'Missing sessionId'});
  });
}
