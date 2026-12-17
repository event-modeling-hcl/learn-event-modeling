import 'package:learn_event_modeling/ui/architecture_and_ui_svg.dart';
import 'package:learn_event_modeling/ui/full_board_svg.dart';
import 'package:test/test.dart';

void main() {
  test('buildFullBoardSvg renders all 3 iterations with translation read model and slice deltas', () {
    final v1 = buildFullBoardSvg(iteration: 1);
    expect(v1, contains('+12 vertical slices added'));
    expect(v1, contains('Information Completeness Check'));
    expect(v1, contains('Quote bot'));
    expect(v1, contains('Payments'));
    expect(v1, contains('Translator'));
    expect(v1, contains('payment_gateway'));
    expect(v1, isNot(contains('FStore SQL')));

    final v2 = buildFullBoardSvg(iteration: 2);
    expect(v2, contains('ONLY SLICE REBUILT'));
    expect(v2, contains('~1 slice updated (price_to_accept)'));
    expect(v2, contains('bike_received.problem from Event Store'));

    final v3 = buildFullBoardSvg(iteration: 3);
    expect(v3, contains('NEW IN ITER 3'));
    expect(v3, contains('history kept'));
    expect(v3, contains('-1 slice removed (send_price_quote)'));
    expect(v3, contains('+2 added (decline_price, declined_bikes)'));
  });

  test('buildShopUiMockupSvg and buildArchitectureSvg use Event Store and business-friendly slice names', () {
    for (final iter in const [1, 2, 3]) {
      final ui = buildShopUiMockupSvg(iteration: iter);
      final arch = buildArchitectureSvg(iteration: iter);
      expect(ui, contains('<svg'));
      expect(ui, isNot(contains('FStore SQL')));
      expect(arch, contains('Event Store (Facts Store)'));
      expect(arch, contains('Decision Slice'));
      expect(arch, contains('Translation Slice'));
      expect(arch, contains('ZERO Cross-Slice Imports'));
      expect(arch, isNot(contains('FModel')));
      expect(arch, isNot(contains('FStore SQL')));
    }
    expect(buildShopUiMockupSvg(iteration: 2), contains('1 SLICE REBUILT'));
    expect(buildShopUiMockupSvg(iteration: 3), contains('Decline price'));
    expect(buildShopUiMockupSvg(iteration: 3), contains('Declined Bikes'));
  });
}
