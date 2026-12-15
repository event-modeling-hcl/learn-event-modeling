import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/platform/event_store/json_event_store.dart';
import 'package:test/test.dart';

final class _FakeJsonStorage implements JsonStorage {
  String? value;

  @override
  String? read() => value;

  @override
  void write(String json) {
    value = json;
  }

  @override
  void clear() {
    value = null;
  }
}

void main() {
  group('InMemoryEventStore', () {
    test('appends events and queries by tag and event type in order', () async {
      final store = InMemoryEventStore(
        extractTags: (event) => workshopEventTags(event as WorkshopEvent),
      );
      final s1 = SessionId('session-1');
      final s2 = SessionId('session-2');

      await store
          .append(
            Stream.fromIterable([
              WorkshopStartedEvent(sessionId: s1),
              WorkshopStartedEvent(sessionId: s2),
              StageFinishedEvent(sessionId: s1, stage: Stage('listening')),
            ]),
          )
          .drain<void>();

      final startedForS1 = await store
          .streamFor(tag: 'sessionId', value: 'session-1', eventTypes: [WorkshopStartedEvent])
          .toList();
      expect(startedForS1, [WorkshopStartedEvent(sessionId: s1)]);

      final combinedForS1 = await store.streamForQueries([
        (tag: 'sessionId', value: 'session-1', eventType: WorkshopStartedEvent),
        (tag: 'sessionId', value: 'session-1', eventType: StageFinishedEvent),
      ]).toList();
      expect(combinedForS1, [
        WorkshopStartedEvent(sessionId: s1),
        StageFinishedEvent(sessionId: s1, stage: Stage('listening')),
      ]);
    });
  });

  group('JsonEventStore', () {
    test('persists appended events as JSON and reloads them on restart', () async {
      final storage = _FakeJsonStorage();
      final s1 = SessionId('session-1');
      final store = JsonEventStore(
        storage: storage,
        extractTags: (event) => workshopEventTags(event as WorkshopEvent),
        encode: (event) => encodeWorkshopEvent(event as WorkshopEvent),
        decode: decodeWorkshopEvent,
      );

      await store
          .append(
            Stream.fromIterable([
              WorkshopStartedEvent(sessionId: s1),
              FactFoundEvent(
                sessionId: s1,
                expert: Expert('rosa'),
                phrase: Phrase('I receive the bike'),
                factName: FactName('Bike received'),
              ),
            ]),
          )
          .drain<void>();

      expect(storage.value, isNotNull);

      final reloaded = JsonEventStore(
        storage: storage,
        extractTags: (event) => workshopEventTags(event as WorkshopEvent),
        encode: (event) => encodeWorkshopEvent(event as WorkshopEvent),
        decode: decodeWorkshopEvent,
      );

      expect(reloaded.events, [
        WorkshopStartedEvent(sessionId: s1),
        FactFoundEvent(
          sessionId: s1,
          expert: Expert('rosa'),
          phrase: Phrase('I receive the bike'),
          factName: FactName('Bike received'),
        ),
      ]);

      reloaded.clear();
      expect(reloaded.events, isEmpty);
      expect(storage.value, isNull);
    });
  });
}
