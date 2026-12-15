import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/platform/event_store/in_memory_event_store.dart';
import 'package:learn_event_modeling/slices/write_rule/command.dart';
import 'package:learn_event_modeling/slices/write_rule/decider.dart';
import 'package:learn_event_modeling/slices/write_rule/errors.dart';
import 'package:learn_event_modeling/slices/write_rule/repository.dart';
import 'package:test/test.dart';
import '../../support/application/decider_test_event_sourced_dsl.dart';

final _sid = SessionId('session-1'), _w0 = WhenAction('Idris starts the repair.');
final _g0 = GivenCase('The price is proposed. The customer has not answered.');
final _t0 = ThenOutcome('Refused: “The customer has not accepted the price.”');

void main() {
  test('loads session stream and appends RuleWrittenEvent', () async {
    final store = InMemoryEventStore(
      extractTags: (e) => workshopEventTags(e as WorkshopEvent),
      initialEvents: [StageFinishedEvent(sessionId: _sid, stage: Stage('asking_about_rule'))],
    );
    await writeRuleDecider
        .givenEventRepository(WriteRuleEventRepository(store))
        .whenCommand(WriteRuleCommand(sessionId: _sid, givenCase: _g0, whenAction: _w0, thenOutcome: _t0))
        .thenEvents([RuleWrittenEvent(sessionId: _sid, givenCase: _g0, whenAction: _w0, thenOutcome: _t0)]);
    expect(store.events, hasLength(2));
  });
  test('GoodCaseNotRuleError appends nothing to event store', () async {
    final store = InMemoryEventStore(extractTags: (e) => workshopEventTags(e as WorkshopEvent));
    await writeRuleDecider
        .givenEventRepository(WriteRuleEventRepository(store))
        .whenCommand(
          WriteRuleCommand(
            sessionId: _sid,
            givenCase: GivenCase('The customer has accepted the price.'),
            whenAction: _w0,
            thenOutcome: ThenOutcome('Repair started.'),
          ),
        )
        .thenError(isA<GoodCaseNotRuleError>());
    expect(store.events, isEmpty);
  });
}
