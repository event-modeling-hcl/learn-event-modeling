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
    // Automation and translation gears and notes render (multi-word titles split into two text lines).
    expect(svg, contains('Quote sender'));
    expect(svg, contains('Quotes to</text>'));
    expect(svg, contains('Quote</text>'));
    expect(svg, contains('sent</text>'));
    expect(svg, contains('Pay translator'));
    expect(svg, contains('Payment</text>'));
    expect(svg, contains('captured</text>'));
    expect(svg, contains('Record</text>'));
    expect(svg, contains('Repair</text>'));
    expect(svg, contains('paid</text>'));
  });
}
