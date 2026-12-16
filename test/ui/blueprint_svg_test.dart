import 'package:learn_event_modeling/ui/architecture_and_ui_svg.dart';
import 'package:learn_event_modeling/ui/full_board_svg.dart';
import 'package:test/test.dart';

void main() {
  test('buildFullBoardSvg renders all 3 iterations with screens, gears, and completeness checks', () {
    final v1 = buildFullBoardSvg(iteration: 1);
    expect(v1, contains('Iteration 1'));
    expect(v1, contains('Information Completeness Check'));
    expect(v1, contains('Quote bot'));
    expect(v1, contains('Translator'));
    expect(v1, contains('payment_gateway'));

    final v2 = buildFullBoardSvg(iteration: 2);
    expect(v2, contains('ONLY SLICE REBUILT'));
    expect(v2, contains('bike_received.problem'));

    final v3 = buildFullBoardSvg(iteration: 3);
    expect(v3, contains('NEW IN ITER 3'));
    expect(v3, contains('history kept'));
    expect(v3, contains('rm -rf lib/slices/send_price_quote/'));
  });

  test('buildShopUiMockupSvg and buildArchitectureSvg render all 3 iterations', () {
    for (final iter in const [1, 2, 3]) {
      final ui = buildShopUiMockupSvg(iteration: iter);
      final arch = buildArchitectureSvg(iteration: iter);
      expect(ui, contains('<svg'));
      expect(arch, contains('FStore SQL'));
      expect(arch, contains('FModel Decider'));
      expect(arch, contains('ZERO Cross-Slice Imports'));
    }
    expect(buildShopUiMockupSvg(iteration: 2), contains('1 SLICE REBUILT'));
    expect(buildShopUiMockupSvg(iteration: 3), contains('Decline price'));
    expect(buildShopUiMockupSvg(iteration: 3), contains('Declined Bikes'));
  });
}
