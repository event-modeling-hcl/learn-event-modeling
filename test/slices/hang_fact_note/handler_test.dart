import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/composition/vertical_slice.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/hang_fact_note/module.dart';
import 'package:test/test.dart';

void main() {
  test('HangFactNoteHandler handles happy path and catches NoNoteInHandError', () async {
    final store = InMemoryEventStore(extractTags: (e) => workshopEventTags(e as WorkshopEvent));
    final api = ApiRegistry();
    final serialization = SerializationRegistry();
    const HangFactNoteSlice()
      ..registerApi(api, AppContext(eventStore: store))
      ..registerSerialization(serialization);

    final route = api.routes['command:hang_fact_note']!;
    final ok = await route({'sessionId': 'session-1', 'factName': 'Bike received', 'place': 1}) as Map<String, Object?>;
    const ev = {'type': 'FactNoteHungEvent', 'sessionId': 'session-1', 'factName': 'Bike received', 'place': 1};
    expect(ok, {
      'ok': true,
      'events': [ev],
    });
    const err = {'ok': false, 'error': 'Which fact do you want to hang there? Take a note first.'};
    expect(await route({'sessionId': 'session-1', 'place': 3}), err);
    expect(serialization.codecs.keys, containsAll(['FactNoteHungEvent', 'FactNoteMisplacedEvent']));
  });
}
