import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/composition/workshop_controller.dart';
import 'package:learn_event_modeling/platform/event_store/json_event_store.dart';
import 'package:test/test.dart';

final class _MemoryJsonStorage implements JsonStorage {
  String? raw;

  @override
  String? read() => raw;

  @override
  void write(String json) {
    raw = json;
  }

  @override
  void clear() {
    raw = null;
  }
}

void main() {
  test('full playthrough through all 14 vertical slices persists to JSON and restarts cleanly', () async {
    final storage = _MemoryJsonStorage();
    JsonEventStore newStore() => JsonEventStore(
      storage: storage,
      extractTags: (e) => workshopEventTags(e as WorkshopEvent),
      encode: (e) => encodeWorkshopEvent(e as WorkshopEvent),
      decode: decodeWorkshopEvent,
    );

    final ctrl = WorkshopController(eventStore: newStore());
    expect(ctrl.apiRegistry.routes.length, 14);
    expect((await ctrl.loadSnapshot()).activeSessionId, isNull);

    // Step 1: Start & Listen
    final sid = await ctrl.startWorkshop();
    expect(sid, SessionId('session-1'));
    final struck = await ctrl.selectPhrase(sid, 'rosa', 'is often in a hurry');
    expect(struck.eveQuestion, contains('mood'));
    for (final (ex, ph) in [
      ('rosa', 'I receive the bike'),
      ('rosa', 'the customer accepts the price'),
      ('rosa', 'I give the bike back'),
      ('idris', 'I tell the customer the price'),
      ('idris', 'I start the repair'),
      ('idris', 'I finish it'),
    ]) {
      expect((await ctrl.selectPhrase(sid, ex, ph)).eveQuestion, isNull);
    }
    var snap = await ctrl.loadSnapshot();
    expect(snap.rosaPhrases.hiddenFactCount, 0);
    expect(snap.idrisPhrases.hiddenFactCount, 0);
    expect(snap.notesInHand.notes.length, 6);
    await ctrl.continueWorkshop(sid);

    // Step 2: Order
    final badPlace = await ctrl.hangFactNote(sid, 'Price accepted', 1);
    expect(badPlace.hung, isFalse);
    expect(badPlace.eveQuestion, 'Can a customer accept a price that nobody proposed?');
    for (final (i, fact) in [
      'Bike received',
      'Price proposed',
      'Price accepted',
      'Repair started',
      'Repair finished',
      'Bike returned',
    ].indexed) {
      expect((await ctrl.hangFactNote(sid, fact, i + 1)).hung, isTrue);
    }
    await ctrl.continueWorkshop(sid);

    // Step 3: Decisions
    snap = await ctrl.loadSnapshot();
    expect(snap.currentQuestion.questionId, QuestionId('decision_for_bike_received'));
    expect((await ctrl.answerQuestion(sid, 'decision_for_bike_received', 'Receive the bike')).eveReply, isNotNull);
    expect((await ctrl.answerQuestion(sid, 'decision_for_price_proposed', 'Propose a price')).eveReply, isNotNull);
    await ctrl.continueWorkshop(sid);

    // Step 4: Information
    expect(
      (await ctrl.answerQuestion(
        sid,
        'source_of_phone_number',
        'Rosa writes the number down when she receives the bike',
      )).eveReply,
      isNotNull,
    );
    await ctrl.continueWorkshop(sid);

    // Step 5: Rule
    expect(
      (await ctrl.answerQuestion(
        sid,
        'question_for_disagreement',
        'What happened the last time when somebody started without a yes?',
      )).eveReply,
      isNotNull,
    );
    await ctrl.continueWorkshop(sid);
    final goodCase = await ctrl.writeRule(
      sid,
      'The customer has accepted the price.',
      'Idris starts the repair.',
      'Repair started.',
    );
    expect(goodCase.accepted, isFalse);
    final ruleOk = await ctrl.writeRule(
      sid,
      'The price is proposed. The customer has not answered.',
      'Idris starts the repair.',
      'Refused: “The customer has not accepted the price.”',
    );
    expect(ruleOk.accepted, isTrue);
    await ctrl.continueWorkshop(sid);

    // Step 6: Automations & Translation
    snap = await ctrl.loadSnapshot();
    expect(snap.stage, SessionLifecycleState.learningAutomations);
    expect(snap.currentQuestion.questionId, QuestionId('automation_for_quote'));
    expect(
      (await ctrl.answerQuestion(
        sid,
        'automation_for_quote',
        'A todo list feeds a processor gear, which sends a command',
      )).eveReply,
      isNotNull,
    );
    expect(
      (await ctrl.answerQuestion(
        sid,
        'translation_for_payment',
        'External event fills a read model, then a translating automation runs Record payment',
      )).eveReply,
      isNotNull,
    );
    snap = await ctrl.loadSnapshot();
    expect(snap.wall.automationNote, isTrue);
    expect(snap.wall.translationNote, isTrue);
    await ctrl.continueWorkshop(sid);

    // Step 7: Open question
    expect((await ctrl.answerQuestion(sid, 'customer_declines_price', 'I ask Rosa')).eveReply, isNotNull);
    await ctrl.continueWorkshop(sid);
    await ctrl.hangOpenQuestion(sid, 'Does the customer pay for a check?');

    // Step 8: Review (reload from JSON storage mid-game!)
    final reloaded = WorkshopController(eventStore: newStore());
    snap = await reloaded.loadSnapshot();
    expect(snap.stage, SessionLifecycleState.reviewing);
    expect(snap.currentQuestion.questionId, QuestionId('review_fact'));
    await reloaded.answerQuestion(sid, 'review_fact', 'Appointment canceled');
    snap = await reloaded.loadSnapshot();
    expect(snap.currentQuestion.questionId, QuestionId('review_order'));
    await reloaded.answerQuestion(sid, 'review_order', 'Invoice sent');
    await reloaded.continueWorkshop(sid);

    snap = await reloaded.loadSnapshot();
    expect(snap.stage, SessionLifecycleState.finished);
    expect(snap.progress.doneSteps.length, 8);
    expect(snap.result.topicsToRethink, ['what an event is', 'the order of events']);
    expect(snap.result.modelFile, contains('Does the customer pay for a check?'));
    expect(snap.eventLog.first, WorkshopStartedEvent(sessionId: sid));
    expect(snap.rawJson, contains('WorkshopStartedEvent'));
    expect(snap.rawJson, contains('OpenQuestionHungEvent'));

    // Step 9: Iteration 2 (bounded 1-slice fix)
    await reloaded.continueWorkshop(sid);
    snap = await reloaded.loadSnapshot();
    expect(snap.stage, SessionLifecycleState.iterationTwo);
    expect(snap.currentQuestion.questionId, QuestionId('iter2_information_completeness'));
    expect(
      (await reloaded.answerQuestion(
        sid,
        'iter2_information_completeness',
        'No — Bike received already recorded problem in the Event Store',
      )).eveReply,
      isNotNull,
    );
    expect(
      (await reloaded.answerQuestion(
        sid,
        'iter2_bounded_slice',
        'Only the price_to_accept slice — zero other slices change',
      )).eveReply,
      isNotNull,
    );
    snap = await reloaded.loadSnapshot();
    expect(snap.wall.priceProblemAdded, isTrue);
    await reloaded.continueWorkshop(sid);

    // Step 10: Iteration 3 (delete slice, keep event history, add decline path)
    snap = await reloaded.loadSnapshot();
    expect(snap.stage, SessionLifecycleState.iterationThree);
    expect(snap.currentQuestion.questionId, QuestionId('iter3_delete_slice'));
    expect(
      (await reloaded.answerQuestion(
        sid,
        'iter3_delete_slice',
        'Delete the slice folder; historical quote_sent events stay in the Event Store',
      )).eveReply,
      isNotNull,
    );
    expect(
      (await reloaded.answerQuestion(
        sid,
        'iter3_add_decline',
        'Add two new isolated slice folders reading existing events from the Event Store',
      )).eveReply,
      isNotNull,
    );
    snap = await reloaded.loadSnapshot();
    expect(snap.wall.quoteAutomationRemoved, isTrue);
    expect(snap.wall.declineSlicesAdded, isTrue);
    await reloaded.continueWorkshop(sid);
    snap = await reloaded.loadSnapshot();
    expect(snap.stage, SessionLifecycleState.completed);
    expect(snap.progress.doneSteps.length, 10);

    // Restart returns to Welcome and keeps previous events in append-only log
    await reloaded.restartWorkshop(sid);
    final afterRestart = await reloaded.loadSnapshot();
    expect(afterRestart.activeSessionId, isNull);
    expect(afterRestart.eventLog.last, WorkshopRestartedEvent(sessionId: sid));
    expect(await reloaded.startWorkshop(), SessionId('session-2'));

    reloaded.clearStorage();
    final cleared = await reloaded.loadSnapshot();
    expect(cleared.activeSessionId, isNull);
    expect(cleared.eventLog, isEmpty);
    expect(storage.raw, isNull);
  });
}
