import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/composition/vertical_slice.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/workshop_progress/module.dart';
import 'package:learn_event_modeling/slices/workshop_progress/repository.dart';
import 'package:learn_event_modeling/slices/workshop_progress/service.dart';
import 'package:learn_event_modeling/slices/workshop_progress/state.dart';
import 'package:learn_event_modeling/slices/workshop_progress/view.dart';
import 'package:test/test.dart';

import '../../support/application/view_test_dsl.dart';

void main() {
  final sessionId = SessionId('session-1');
  List<({String tag, String value})> tags(Object event) => workshopEventTags(event as WorkshopEvent);
  WorkshopProgressState expected(String current, List<String> done) => WorkshopProgressState(
    currentStep: StepName(current),
    doneSteps: [for (final s in done) StepName(s)],
  );

  InMemoryEventStore store([List<WorkshopEvent> events = const []]) =>
      InMemoryEventStore(extractTags: tags, initialEvents: events);

  test('before_the_start returns Listen with empty doneSteps via givenEphemeralRepository', () async {
    await workshopProgressView
        .givenEphemeralRepository(WorkshopProgressEphemeralViewRepository(store()))
        .whenQuery(sessionId)
        .thenState(expected('Listen', []));
  });

  test('listening_is_done returns Order with Listen done via givenEphemeralRepository', () async {
    final s = store([
      WorkshopStartedEvent(sessionId: sessionId),
      StageFinishedEvent(sessionId: sessionId, stage: Stage('listening')),
    ]);
    await workshopProgressView
        .givenEphemeralRepository(WorkshopProgressEphemeralViewRepository(s))
        .whenQuery(sessionId)
        .thenState(expected('Order', ['Listen']));
  });

  test('the_open_question_leads_to_the_review via service and slice handler', () async {
    final s = store([
      StageFinishedEvent(sessionId: sessionId, stage: Stage('asking_about_open_question')),
      OpenQuestionHungEvent(sessionId: sessionId, openQuestion: OpenQuestion('What if customer declines?')),
    ]);
    final state = await WorkshopProgressService(eventStore: s).query(sessionId);
    expect(
      state,
      expected('Review', ['Listen', 'Order', 'Decisions', 'Information', 'Rule', 'Automations', 'Open question']),
    );

    final api = ApiRegistry();
    const WorkshopProgressSlice().registerApi(api, AppContext(eventStore: s));
    expect(await api.routes['query:workshop_progress']!({'sessionId': 'session-1'}), {
      'currentStep': 'Review',
      'doneSteps': ['Listen', 'Order', 'Decisions', 'Information', 'Rule', 'Automations', 'Open question'],
    });
  });
}
