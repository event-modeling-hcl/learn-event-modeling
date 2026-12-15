import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/composition/vertical_slice.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/workshop_result/dto.dart';
import 'package:learn_event_modeling/slices/workshop_result/module.dart';
import 'package:learn_event_modeling/slices/workshop_result/repository.dart';
import 'package:learn_event_modeling/slices/workshop_result/service.dart';
import 'package:learn_event_modeling/slices/workshop_result/state.dart';
import 'package:learn_event_modeling/slices/workshop_result/view.dart';
import 'package:test/test.dart';

import '../../support/application/view_test_dsl.dart';

void main() {
  final s1 = SessionId('session-1');
  final expectedModel = renderBikeRepairShopModel('Custom "open" question?');
  InMemoryEventStore storeWithEvents() => InMemoryEventStore(
    extractTags: (event) => workshopEventTags(event as WorkshopEvent),
    initialEvents: [
      FactNoteMisplacedEvent(
        sessionId: s1,
        factName: FactName('Price accepted'),
        place: Place(1),
        eveQuestion: EveQuestion('Why?'),
      ),
      OpenQuestionHungEvent(sessionId: s1, openQuestion: OpenQuestion('Custom "open" question?')),
      StageFinishedEvent(sessionId: s1, stage: Stage('reviewing')),
    ],
  );

  test('ephemeral repository and service query project workshop_result', () async {
    final store = storeWithEvents();
    final expected = WorkshopResultState(topicsToRethink: const ['the order of events'], modelFile: expectedModel);
    await workshopResultView
        .givenEphemeralRepository(WorkshopResultEphemeralViewRepository(store))
        .whenQuery(s1)
        .thenState(expected);
    expect(await WorkshopResultService(eventStore: store).query(s1), expected);
  });

  test('WorkshopResultSlice registers query route and returns encoded DTO', () async {
    const slice = WorkshopResultSlice();
    final apiRegistry = ApiRegistry();
    slice.registerApi(apiRegistry, AppContext(eventStore: storeWithEvents()));
    slice.registerSerialization(SerializationRegistry());
    expect(slice.name, 'workshop_result');
    final route = apiRegistry.routes['query:workshop_result']!;
    final expectedDto = WorkshopResultDto(topicsToRethink: const ['the order of events'], modelFile: expectedModel);
    expect(await route({'sessionId': 'session-1'}), expectedDto.toJson());
    expect(() => route(const {}), throwsArgumentError);
  });
}
