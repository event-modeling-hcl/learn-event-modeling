import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../slices/workshop_result/bike_repair_shop_model.g.dart';
import 'architecture_and_ui_svg.dart';
import 'full_board_svg.dart';

enum BlueprintTab { board, shopUi, architecture, model }

/// Modal studio showing the Full Board, generated Shop UI, Slice Architecture, and `.em.hcl` files.
class BlueprintStudioOverlay extends StatelessComponent {
  const BlueprintStudioOverlay({
    super.key,
    required this.open,
    required this.iteration,
    required this.tab,
    required this.iterationOneModel,
    required this.copyStatus,
    required this.onSelectIteration,
    required this.onSelectTab,
    required this.onCopyModel,
    required this.onClose,
  });

  final bool open;
  final int iteration;
  final BlueprintTab tab;
  final String iterationOneModel;
  final String copyStatus;
  final void Function(int iter) onSelectIteration;
  final void Function(BlueprintTab tab) onSelectTab;
  final void Function(String modelText) onCopyModel;
  final VoidCallback onClose;

  String get _activeModel => switch (iteration) {
    2 => bikeRepairShopV2Model,
    3 => bikeRepairShopV3Model,
    _ => iterationOneModel,
  };

  @override
  Component build(BuildContext context) {
    if (!open) return .empty();
    return div(
      id: 'blueprint-backdrop',
      classes: 'help-backdrop',
      events: {
        'click': (event) {
          if (event.target == event.currentTarget) onClose();
        },
      },
      [
        div(
          classes: 'blueprint-modal',
          attributes: {'role': 'dialog', 'aria-modal': 'true', 'aria-labelledby': 'blueprint-title'},
          [
            div(classes: 'help-head', [
              h2(id: 'blueprint-title', [.text('Bicycle Repair Shop Blueprint Studio')]),
              button(
                type: .button,
                classes: 'help-close',
                attributes: {'aria-label': 'Close blueprint studio'},
                onClick: onClose,
                [.text('×')],
              ),
            ]),
            div(classes: 'bp-bar', [
              div(classes: 'bp-pills', [
                for (final (num, label) in const [
                  (1, 'Iteration 1: MVP'),
                  (2, 'Iteration 2: 1-Slice Fix'),
                  (3, 'Iteration 3: Delete & Evolve'),
                ])
                  button(
                    type: .button,
                    classes: iteration == num ? 'bp-pill active' : 'bp-pill',
                    onClick: () => onSelectIteration(num),
                    [.text(label)],
                  ),
              ]),
              div(classes: 'bp-tabs', [
                for (final (t, label) in const [
                  (BlueprintTab.board, 'Full Board'),
                  (BlueprintTab.shopUi, 'Shop App UI'),
                  (BlueprintTab.architecture, 'Slice Architecture'),
                  (BlueprintTab.model, '.em.hcl Model'),
                ])
                  button(
                    type: .button,
                    classes: tab == t ? 'bp-tab active' : 'bp-tab',
                    onClick: () => onSelectTab(t),
                    [.text(label)],
                  ),
              ]),
            ]),
            div(classes: 'bp-body', [
              if (tab != BlueprintTab.model)
                p(classes: 'bp-swipe-hint', [.text('↔ Swipe diagram left or right to inspect')]),
              switch (tab) {
                BlueprintTab.board => div(classes: 'bp-svg-wrap', [RawText(buildFullBoardSvg(iteration: iteration))]),
                BlueprintTab.shopUi => div(classes: 'bp-svg-wrap', [
                  RawText(buildShopUiMockupSvg(iteration: iteration)),
                ]),
                BlueprintTab.architecture => div(classes: 'bp-svg-wrap', [
                  RawText(buildArchitectureSvg(iteration: iteration)),
                ]),
                BlueprintTab.model => div([
                  div(classes: 'row', [
                    button(
                      type: .button,
                      classes: 'go',
                      onClick: () => onCopyModel(_activeModel),
                      [.text('Copy Iteration $iteration .em.hcl')],
                    ),
                    if (copyStatus.isNotEmpty) span(classes: 'raw-status', [.text(copyStatus)]),
                  ]),
                  pre(classes: 'bp-code', attributes: {'tabindex': '0'}, [.text(_activeModel)]),
                ]),
              },
            ]),
          ],
        ),
      ],
    );
  }
}
