import 'package:learn_event_modeling/bounded_contexts/workshop/api.dart';
import 'package:learn_event_modeling/ui/workshop_svg.dart';
import 'package:test/test.dart';

void main() {
  test('buildWallSvg renders screens with actors and routes read models up to screens, never to commands', () {
    final places = [
      const WallPlace(
        place: 1,
        factName: 'Bike received',
        decisionName: 'Receive the bike',
        decisionActor: 'Shop owner, Rosa',
        listName: 'Bikes to check',
      ),
      const WallPlace(
        place: 2,
        factName: 'Price proposed',
        decisionName: 'Propose a price',
        decisionActor: 'Mechanic, Idris',
      ),
      const WallPlace(
        place: 3,
        factName: 'Price accepted',
        decisionName: 'Accept the price',
        decisionActor: 'Customer',
      ),
      const WallPlace(place: 4),
      const WallPlace(place: 5),
      const WallPlace(place: 6),
    ];

    final svg = buildWallSvg(
      places: places,
      ruleNote: true,
      openQuestionNote: true,
      automationNote: true,
      translationNote: true,
      priceProblemAdded: true,
      quoteAutomationRemoved: true,
      declineSlicesAdded: true,
      orderingStage: false,
      hasSelectedNoteInHand: false,
      settledNotes: const {},
    );

    expect(svg, contains('class="screen-sticky"'));
    expect(svg, contains('class="actor-sticky"'));
    expect(svg, contains('Receive form'));
    expect(svg, contains('Price form'));
    expect(svg, contains('Price card'));
    // Read model arrow routes upward to the screen row (y=96), never horizontally at rowCommandY (y=206).
    expect(svg, contains('Q760.0 96 872.0 96'));
    expect(svg, isNot(contains('122h54')));
    expect(svg, isNot(contains('206h54')));
    // Automation, translation read model, and iteration slice deltas render.
    expect(svg, contains('Quote sender'));
    expect(svg, contains('REMOVED'));
    expect(svg, contains('history kept'));
    expect(svg, contains('Payments</text>'));
    expect(svg, contains('todo</text>'));
    expect(svg, contains('Pay translator'));
    expect(svg, contains('ITER 2 · +problem'));
    expect(svg, contains('ITER 3 · +2 NEW SLICES'));
    expect(svg, contains('Decline card'));
    expect(svg, contains('Declined</text>'));
  });
}
