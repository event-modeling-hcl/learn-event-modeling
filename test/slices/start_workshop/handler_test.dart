import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/composition/vertical_slice.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/start_workshop/handler.dart';
import 'package:learn_event_modeling/slices/start_workshop/module.dart';
import 'package:learn_event_modeling/slices/start_workshop/service.dart';
import 'package:test/test.dart';

void main() {
  InMemoryEventStore newStore() =>
      InMemoryEventStore(extractTags: (event) => workshopEventTags(event as WorkshopEvent));

  test('StartWorkshopHandler parses input and persists WorkshopStartedEvent', () async {
    final store = newStore();
    final handler = StartWorkshopHandler(StartWorkshopService(eventStore: store));
    final expected = WorkshopStartedEvent(sessionId: SessionId('session-1'));

    expect(await handler.handle({'sessionId': 'session-1'}), [expected]);
    expect(store.events, [expected]);
  });

  test('StartWorkshopHandler throws ArgumentError when sessionId is missing or empty', () {
    final handler = StartWorkshopHandler(StartWorkshopService(eventStore: newStore()));
    expect(() => handler.handle(const {}), throwsArgumentError);
    expect(() => handler.handle({'sessionId': ''}), throwsArgumentError);
  });

  test('StartWorkshopSlice registers command route and WorkshopStartedEvent codec', () async {
    const slice = StartWorkshopSlice();
    final apiRegistry = ApiRegistry();
    final serializationRegistry = SerializationRegistry();
    slice.registerApi(apiRegistry, AppContext(eventStore: newStore()));
    slice.registerSerialization(serializationRegistry);

    expect(slice.name, 'start_workshop');
    expect(apiRegistry.routes.containsKey('command:start_workshop'), isTrue);
    final expected = WorkshopStartedEvent(sessionId: SessionId('session-1'));
    expect(await apiRegistry.routes['command:start_workshop']!({'sessionId': 'session-1'}), [expected]);

    final codec = serializationRegistry.codecs['WorkshopStartedEvent']!;
    expect(codec.decode(codec.encode(expected)), expected);
  });
}
