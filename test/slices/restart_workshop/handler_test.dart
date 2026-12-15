import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/composition/vertical_slice.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/restart_workshop/handler.dart';
import 'package:learn_event_modeling/slices/restart_workshop/module.dart';
import 'package:test/test.dart';

void main() {
  test('RestartWorkshopSlice registers route, serialization, and handles valid and invalid input', () async {
    final sessionId = SessionId('session-1');
    final restarted = WorkshopRestartedEvent(sessionId: sessionId);
    final store = InMemoryEventStore(
      extractTags: (e) => workshopEventTags(e as WorkshopEvent),
      initialEvents: [WorkshopStartedEvent(sessionId: sessionId)],
    );
    final api = ApiRegistry();
    final ser = SerializationRegistry();
    const slice = RestartWorkshopSlice();
    expect(slice.name, 'restart_workshop');
    slice.registerApi(api, AppContext(eventStore: store));
    slice.registerSerialization(ser);

    final route = api.routes['command:restart_workshop']!;
    final accepted = await route({'sessionId': 'session-1'});
    expect(accepted, isA<RestartWorkshopAccepted>().having((r) => r.events, 'events', [restarted]));
    expect(await route({'sessionId': ''}), isA<RestartWorkshopRejected>());
    expect(await route({}), isA<RestartWorkshopRejected>());
    final codec = ser.codecs['WorkshopRestartedEvent']!;
    expect(codec.decode(codec.encode(restarted)), restarted);
  });
}
