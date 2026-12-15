import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/composition/vertical_slice.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/select_phrase/command.dart';
import 'package:learn_event_modeling/slices/select_phrase/errors.dart';
import 'package:learn_event_modeling/slices/select_phrase/handler.dart';
import 'package:learn_event_modeling/slices/select_phrase/module.dart';
import 'package:learn_event_modeling/slices/select_phrase/service.dart';
import 'package:test/test.dart';

void main() {
  test('SelectPhraseHandler returns accepted event and catches domain errors', () async {
    final sid = SessionId('session-1');
    final store = InMemoryEventStore(
      extractTags: (e) => workshopEventTags(e as WorkshopEvent),
      initialEvents: [WorkshopStartedEvent(sessionId: sid)],
    );
    final handler = SelectPhraseHandler(SelectPhraseService(eventStore: store));
    final cmd = SelectPhraseCommand(sessionId: sid, expert: Expert('rosa'), phrase: Phrase('I receive the bike'));
    final accepted = await handler.handle(cmd);
    expect(accepted, isA<SelectPhraseAccepted>());
    expect((accepted as SelectPhraseAccepted).events.single, isA<FactFoundEvent>());
    final rejected = await handler.handle(cmd);
    expect(rejected, isA<SelectPhraseRejected>());
    expect((rejected as SelectPhraseRejected).error, isA<PhraseAlreadySelectedError>());
    final registry = ApiRegistry();
    const SelectPhraseSlice().registerApi(registry, AppContext(eventStore: store));
    final res = await registry.routes['command:select_phrase']!({
      'sessionId': 'session-1',
      'expert': 'idris',
      'phrase': 'I start the repair',
    });
    expect((res as Map<String, Object?>)['ok'], true);
  });
}
