import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/composition/vertical_slice.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/phrases_heard/module.dart';
import 'package:learn_event_modeling/slices/phrases_heard/query.dart';
import 'package:learn_event_modeling/slices/phrases_heard/repository.dart';
import 'package:learn_event_modeling/slices/phrases_heard/service.dart';
import 'package:learn_event_modeling/slices/phrases_heard/state.dart';
import 'package:learn_event_modeling/slices/phrases_heard/view.dart';
import 'package:test/test.dart';

import '../../support/application/view_test_dsl.dart';

void main() {
  final sessionId = SessionId('session-1');
  final rosa = Expert('rosa');
  final query = PhrasesHeardQuery(sessionId: sessionId, expert: rosa);
  final found = FactFoundEvent(
    sessionId: sessionId,
    expert: rosa,
    phrase: Phrase('I receive the bike'),
    factName: FactName('Bike received'),
  );
  List<({String tag, String value})> tags(Object event) => workshopEventTags(event as WorkshopEvent);

  test('executes ephemeral view query via givenEphemeralRepository and service', () async {
    final store = InMemoryEventStore(extractTags: tags, initialEvents: [found]);
    final expected = PhrasesHeardState(
      expert: rosa,
      heard: const [HeardPhrase(phrase: 'I receive the bike', factName: 'Bike received', struck: false)],
      hiddenFactCount: 2,
    );
    await buildPhrasesHeardView(
      rosa,
    ).givenEphemeralRepository(PhrasesHeardEphemeralViewRepository(store)).whenQuery(query).thenState(expected);
    expect(await PhrasesHeardService(eventStore: store).query(query), expected);

    const slice = PhrasesHeardSlice();
    final apiRegistry = ApiRegistry();
    slice.registerApi(apiRegistry, AppContext(eventStore: store));
    expect(slice.name, 'phrases_heard');
    expect(await apiRegistry.routes['query:phrases_heard']!({'sessionId': 'session-1', 'expert': 'rosa'}), {
      'expert': 'rosa',
      'heard': [
        {'phrase': 'I receive the bike', 'factName': 'Bike received', 'struck': false},
      ],
      'hiddenFactCount': 2,
    });
  });
}
