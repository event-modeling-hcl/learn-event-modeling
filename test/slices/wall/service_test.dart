import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/composition/vertical_slice.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/wall/module.dart';
import 'package:learn_event_modeling/slices/wall/repository.dart';
import 'package:learn_event_modeling/slices/wall/service.dart';
import 'package:learn_event_modeling/slices/wall/state.dart';
import 'package:learn_event_modeling/slices/wall/view.dart';
import 'package:test/test.dart';

import '../../support/application/view_test_dsl.dart';

void main() {
  final sid = SessionId('session-1');
  final hung = FactNoteHungEvent(sessionId: sid, factName: FactName('Bike received'), place: Place(1));
  InMemoryEventStore newStore(List<WorkshopEvent> initial) =>
      InMemoryEventStore(extractTags: (e) => workshopEventTags(e as WorkshopEvent), initialEvents: initial);

  test('ephemeral repository and service project wall state for sessionId', () async {
    final store = newStore([hung, OpenQuestionHungEvent(sessionId: sid, openQuestion: OpenQuestion('Q?'))]);
    final expected = WallState(
      places: [
        const WallPlace(place: 1, factName: 'Bike received'),
        ...WallState.initial.places.skip(1),
      ],
      openQuestionNote: true,
    );
    await wallView.givenEphemeralRepository(WallEphemeralViewRepository(store)).whenQuery(sid).thenState(expected);
    expect(await WallService(eventStore: store).query(sid), expected);
  });

  test('WallSlice registers query:wall route and encodes wall state', () async {
    const slice = WallSlice();
    final api = ApiRegistry();
    slice.registerApi(api, AppContext(eventStore: newStore([hung])));
    slice.registerSerialization(SerializationRegistry());

    expect(slice.name, 'wall');
    final result = await api.routes['query:wall']!({'sessionId': 'session-1'}) as Map<String, Object?>;
    expect(result['ruleNote'], isFalse);
    expect(result['openQuestionNote'], isFalse);
    expect(result['automationNote'], isFalse);
    expect(result['translationNote'], isFalse);
    expect(result['priceProblemAdded'], isFalse);
    expect(result['quoteAutomationRemoved'], isFalse);
    expect(result['declineSlicesAdded'], isFalse);
    expect((result['places'] as List<Object?>).first, {
      'place': 1,
      'factName': 'Bike received',
      'decisionName': null,
      'decisionActor': null,
      'listName': null,
    });
    expect(() => api.routes['query:wall']!(const {}), throwsArgumentError);
  });
}
