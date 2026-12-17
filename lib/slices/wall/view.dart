import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import 'state.dart';

const _decisions = <int, (String, String)>{
  1: ('Receive the bike', 'Shop owner, Rosa'),
  2: ('Propose a price', 'Mechanic, Idris'),
  3: ('Accept the price', 'Customer'),
  4: ('Start the repair', 'Mechanic, Idris'),
  5: ('Finish the repair', 'Mechanic, Idris'),
  6: ('Return the bike', 'Shop owner, Rosa'),
};

const _lists = <int, String>{1: 'Bikes to check', 3: 'Repairs to start', 5: 'Bikes to return'};

List<WallPlace> _map(List<WallPlace> places, WallPlace Function(WallPlace) fn) =>
    List<WallPlace>.unmodifiable([for (final p in places) fn(p)]);

WallPlace _decide(WallPlace p) => switch (_decisions[p.place]) {
  final d? => p.copyWith(decisionName: d.$1, decisionActor: d.$2),
  null => p,
};

final wallView = View<WallState, WorkshopEvent>(
  initialState: WallState.initial,
  evolve: (state, event) => switch (event) {
    FactNoteHungEvent(:final factName, :final place) => state.copyWith(
      places: _map(state.places, (p) => p.place == place.value ? p.copyWith(factName: factName.value) : p),
    ),
    QuestionAnsweredEvent(:final questionId) when questionId.value == 'decision_for_bike_received' => state.copyWith(
      places: _map(state.places, (p) => p.place == 1 ? _decide(p) : p),
    ),
    QuestionAnsweredEvent(:final questionId) when questionId.value == 'decision_for_price_proposed' => state.copyWith(
      places: _map(state.places, (p) => p.place == 2 ? _decide(p) : p),
    ),
    QuestionAnsweredEvent(:final questionId) when questionId.value == 'source_of_phone_number' => state.copyWith(
      places: _map(state.places, (p) => p.copyWith(listName: _lists[p.place])),
    ),
    QuestionAnsweredEvent(:final questionId) when questionId.value == 'automation_for_quote' => state.copyWith(
      automationNote: true,
    ),
    QuestionAnsweredEvent(:final questionId) when questionId.value == 'translation_for_payment' => state.copyWith(
      translationNote: true,
    ),
    QuestionAnsweredEvent(:final questionId) when questionId.value == 'iter2_bounded_slice' => state.copyWith(
      priceProblemAdded: true,
    ),
    QuestionAnsweredEvent(:final questionId) when questionId.value == 'iter3_delete_slice' => state.copyWith(
      quoteAutomationRemoved: true,
    ),
    QuestionAnsweredEvent(:final questionId) when questionId.value == 'iter3_add_decline' => state.copyWith(
      declineSlicesAdded: true,
    ),
    StageFinishedEvent(:final stage) when stage.value == 'naming_decisions' => state.copyWith(
      places: _map(state.places, _decide),
    ),
    RuleWrittenEvent() => state.copyWith(ruleNote: true),
    OpenQuestionHungEvent() => state.copyWith(openQuestionNote: true),
    _ => state,
  },
);
