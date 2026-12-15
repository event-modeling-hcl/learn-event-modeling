import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/composition/vertical_slice.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/write_rule/module.dart';
import 'package:test/test.dart';

void main() {
  test('WriteRuleSlice registers route, codecs, and handles inputs', () async {
    final store = InMemoryEventStore(extractTags: (e) => workshopEventTags(e as WorkshopEvent));
    final api = ApiRegistry(), serialization = SerializationRegistry();
    const slice = WriteRuleSlice();
    expect(slice.name, 'write_rule');
    slice.registerApi(api, AppContext(eventStore: store));
    slice.registerSerialization(serialization);
    expect(serialization.codecs.keys, containsAll(['RuleWrittenEvent', 'RuleAttemptRejectedEvent']));
    final handler = api.routes['command:write_rule']!;
    expect(
      await handler({
        'sessionId': 'session-1',
        'givenCase': 'The price is proposed. The customer has not answered.',
        'whenAction': 'Idris starts the repair.',
        'thenOutcome': 'Refused: “The customer has not accepted the price.”',
      }),
      {
        'ok': true,
        'events': [isA<Map<String, Object?>>()],
      },
    );
    expect(
      await handler({
        'sessionId': 'session-1',
        'givenCase': 'The customer has accepted the price.',
        'whenAction': 'Idris starts the repair.',
        'thenOutcome': 'Repair started.',
      }),
      {
        'ok': false,
        'error': 'GoodCaseNotRuleError',
        'message': 'This is true, and it is the good case. Which case protects the money?',
      },
    );
  });
}
