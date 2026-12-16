import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'full_board_svg.dart';

/// Modal studio displaying the Full Event Modeling Board across Iterations 1-3.
class BlueprintStudioOverlay extends StatelessComponent {
  const BlueprintStudioOverlay({
    super.key,
    required this.open,
    required this.iteration,
    required this.onSelectIteration,
    required this.onClose,
  });

  final bool open;
  final int iteration;
  final void Function(int iter) onSelectIteration;
  final VoidCallback onClose;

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
            ]),
            div(classes: 'bp-body', [
              div(classes: 'bp-svg-wrap', [RawText(buildFullBoardSvg(iteration: iteration))]),
            ]),
          ],
        ),
      ],
    );
  }
}
