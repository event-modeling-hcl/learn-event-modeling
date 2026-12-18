import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'app_version.dart';

/// Game HUD hint button and modal overlay explaining how to play and controls.
class HelpOverlay extends StatelessComponent {
  const HelpOverlay({
    super.key,
    required this.open,
    required this.onClose,
    required this.onClearStorage,
  });

  final bool open;
  final VoidCallback onClose;
  final VoidCallback onClearStorage;

  @override
  Component build(BuildContext context) {
    if (!open) return .empty();
    return div(
      id: 'help-backdrop',
      classes: 'help-backdrop',
      events: {
        'click': (event) {
          if (event.target == event.currentTarget) onClose();
        },
      },
      [
        div(
          classes: 'help-modal',
          attributes: {
            'role': 'dialog',
            'aria-modal': 'true',
            'aria-labelledby': 'help-title',
          },
          [
            div(classes: 'help-head', [
              h2(id: 'help-title', [.text("How to play Eve's workshop")]),
              button(
                type: .button,
                classes: 'help-close',
                attributes: {'aria-label': 'Close help'},
                onClick: onClose,
                [.text('×')],
              ),
            ]),
            p(classes: 'help-lead', [
              .text(
                'Walk along the paper wall, listen to Rosa and Idris, and build the event model of their bicycle repair shop across three iterations (10 steps): ',
              ),
              b([
                .text(
                  'Listen, Order, Decisions, Information, Rule, Automations, Open question, Review, Iter 2, and Iter 3.',
                ),
              ]),
            ]),
            h3([.text('Domain vs. Event')]),
            div(classes: 'help-concepts', [
              p([
                b([.text('Domain')]),
                .text(
                  ' — The real-world business area you study: its people, daily work, and rules. In this game, the domain is Rosa’s bicycle repair shop.',
                ),
              ]),
              p([
                b([.text('Domain Event')]),
                .text(
                  ' — One concrete fact that happened inside that domain and changed something important, written in the past tense (for example: ',
                ),
                code([.text('Bike received')]),
                .text(', '),
                code([.text('Price accepted')]),
                .text(', '),
                code([.text('Repair finished')]),
                .text(').'),
              ]),
            ]),
            h3([.text('Controls')]),
            ul(classes: 'help-controls', [
              li([
                _kbd('←'),
                .text(' '),
                _kbd('→'),
                .text(' or touch '),
                _kbd('◀'),
                .text(' '),
                _kbd('▶'),
                .text(' — Walk left or right along the workshop floor (tap to step or hold to walk).'),
              ]),
              li([
                b([.text('Swipe or tap the floor')]),
                .text(' — Drag left/right on tablets or phones, or tap any spot along the timeline wall.'),
              ]),
              li([
                b([.text('Click Rosa or Idris')]),
                .text(' — Walk directly to them and listen to their half of the story.'),
              ]),
              li([
                b([.text('Click a numbered place')]),
                .text(' (or press '),
                _kbd('Enter'),
                .text(' / '),
                _kbd('Space'),
                .text(') — Hang the orange fact note you hold in your hand.'),
              ]),
              li([
                b([.text('Blueprint')]),
                .text(
                  ' — Open the Blueprint Studio for the Full Board, generated Shop App UI, Slice Architecture, and all 3 ',
                ),
                code([.text('.em.hcl')]),
                .text(' models.'),
              ]),
              li([
                b([.text('Events')]),
                .text(' — Open the side drawer to watch live events saved to '),
                code([.text('localStorage')]),
                .text(' and the computed read models.'),
              ]),
              li([
                _kbd('?'),
                .text(' / '),
                _kbd('Esc'),
                .text(' — Open or close this guide.'),
              ]),
            ]),
            h3([.text('Sticky notes on the wall')]),
            ul(classes: 'help-legend', [
              li([
                span(classes: 'chip scr', [.text('Screen + Actor')]),
                .text(
                  ' — Wireframe UI with an attached yellow actor sticky. Read models feed screens; commands start from screens (never Read Model → Command).',
                ),
              ]),
              li([
                span(classes: 'chip ev', [.text('Event')]),
                .text(' — A past-tense fact stored in the Event Store (dashed = external system).'),
              ]),
              li([
                span(classes: 'chip cmd', [.text('Command')]),
                .text(' — A decision sent from a screen or processor gear before a fact.'),
              ]),
              li([
                span(classes: 'chip rm', [.text('Read model')]),
                .text(' — A list projecting recorded events to a screen or todo list.'),
              ]),
              li([
                span(classes: 'chip auto', [.text('Gear')]),
                .text(' — An automation (purple) or translating automation (teal) reading from a green read model.'),
              ]),
              li([
                span(classes: 'chip hot', [.text('Open question')]),
                .text(' — An unknown path marked honestly on the wall.'),
              ]),
            ]),
            h3([.text('Why Restart keeps old events (append-only Event Store)')]),
            p(classes: 'help-storage', [
              .text('An Event Store is '),
              b([.text('append-only')]),
              .text(': past facts are never erased, just like a bank ledger never deletes old entries. Clicking '),
              b([.text('Restart')]),
              .text(' appends a '),
              code([.text('WorkshopRestartedEvent')]),
              .text(' to '),
              code([.text("localStorage['eve-workshop-1']")]),
              .text(
                ' and starts a fresh session while keeping earlier sessions visible in the Events drawer. To empty the log completely, click ',
              ),
              b([.text('Clear local storage')]),
              .text(' below (or inside the Events drawer), or delete '),
              code([.text('eve-workshop-1')]),
              .text(' in your browser DevTools (Application → Local Storage).'),
            ]),
            div(classes: 'row', [
              button(type: .button, classes: 'go', onClick: onClose, [.text('Back to the workshop')]),
              button(
                id: 'clear-storage',
                type: .button,
                classes: 'clear-btn',
                onClick: onClearStorage,
                [.text('Clear local storage')],
              ),
            ]),
            p(classes: 'help-version', [.text('Version $appVersion')]),
          ],
        ),
      ],
    );
  }

  Component _kbd(String label) => Component.element(tag: 'kbd', children: [.text(label)]);
}
