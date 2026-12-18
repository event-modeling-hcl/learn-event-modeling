# Changelog

All notable changes to this project are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and the project uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
Each release is a `vX.Y.Z` git tag that matches the `version` in
`pubspec.yaml`.

## [Unreleased]

## [0.4.0] - 2026-12-18

### Added

- A welcome button (“What is a domain and an event?”) and a Domain vs. Event
  callout in the How to play guide explaining the difference between a
  business domain and a domain event.
- An append-only Event Store explanation and a direct Clear local storage
  button inside the Events drawer explaining why Restart appends a
  `WorkshopRestartedEvent` instead of erasing history and how to empty
  `localStorage['eve-workshop-1']`.

### Changed

- Clicking Restart shows an explanation from Eve about the append-only Event
  Store and how to clear local storage.
- The listening prompt and the How to play storage section reinforce Domain
  vs. Event and append-only event history.

## [0.3.0] - 2026-12-17

### Added

- Touch screen controls for tablets and smartphones: on-screen `◀` and `▶`
  walk buttons (tap to step, hold to walk) and horizontal swipe gestures on
  the workshop floor.
- Responsive layout for tablets and smartphones: `100dvh` sizing, safe-area
  insets, a compact two-row header on narrow screens, full-width dialogue
  buttons, a full-height mobile Events drawer, and horizontal swipe scrolling
  with a swipe hint in Blueprint Studio.

### Changed

- The How to play guide and the walking hint mention touch `◀` `▶` buttons
  and swipe gestures.

## [0.2.0] - 2026-12-17

### Added

- An Automations step. The learner models a Quote sender automation and a
  Pay translator that turns the external Payment captured fact into a local
  command through a Payments todo read model.
- Two more iterations of the bike repair shop. Iteration 2 fixes the price
  view in one slice and leaves the other slices unchanged. Iteration 3
  deletes the Quote sender, keeps Quote sent in the history, and answers the
  open question with a decline flow. The workshop now has ten steps.
- Screens on the wall: white wireframe stickies with a yellow actor sticky.
  Read models feed a screen, and commands start from a screen.
- The wall marks the slices that each iteration adds, updates, or removes.
- Blueprint Studio, opened with the Blueprint button: one view for each
  iteration with the tabs Full Board, Shop App UI, Slice Architecture, and
  `.em.hcl` Model. The Full Board shows the added, updated, and removed
  slice counts.
- The models of Iteration 2 and Iteration 3
  (`spec/bike_repair_shop_v2.em.hcl` and `spec/bike_repair_shop_v3.em.hcl`).
  The game shows them as content.
- `make prepare-release version=vX.Y.Z` prepares `pubspec.yaml` and
  `CHANGELOG.md` for a release.

### Changed

- The How to play legend explains the Screen, Actor, and Gear stickies.
- The game says Event Store and Vertical Slice instead of implementation
  names.

### Fixed

- The How to play pill no longer covers the Receive form.
- Disabled buttons have enough contrast.
- The arrows of the Blueprint Studio diagrams show all arrowheads and avoid
  the stickies.

## [0.1.0] - 2026-12-16

### Added

- Eve's workshop, a browser game that teaches event modeling. The learner
  builds the event model of a bicycle repair shop with Eve, Rosa, and Idris
  in seven steps: Listen, Order, Decisions, Information, Rule, Open
  question, and Review.
- An illustrated workshop scene. Walk with the arrow keys or a click on the
  floor, listen to Rosa and Idris, and hang fact notes on the numbered
  places of the paper wall.
- A storybook art style with ink outlines and a sunlit palette: slate-blue
  walls, a wooden floor, and windows onto a blue sky, a meadow, and a castle.
- Characters in the same style. Eve shows the three sticky-note colors: green
  hair for read models, blue attire for commands, and an orange staff for
  events.
- The finished model as an `.em.hcl` file that the learner can copy at the
  end of the workshop.
- Saved progress. Each domain event is stored in `localStorage` under
  `eve-workshop-1`, so a reload continues the session.
- An Events drawer that shows the live event stream (orange), the computed
  read-model state (green), and the raw stored JSON with a copy button.
- A How to play guide (`?` to open, `Esc` to close) with the controls, the
  sticky-note legend, a Clear local storage button, and the release version
  of the game.
- Event-sourced game logic as fmodel-dart vertical slices, one for each
  workflow of `spec/eve_workshop.em.hcl`: Start workshop, Workshop
  progress, Phrases heard, Select phrase, Continue workshop, Notes in hand,
  Hang fact note, Wall, Current question, Answer question, Write rule, Hang
  open question, Workshop result, and Restart workshop.
- Event models in Event Modeling HCL v0.8.0: the game
  (`spec/eve_workshop.em.hcl`), the model that the learner builds
  (`spec/bike_repair_shop.em.hcl`), and the event modeling method
  (`docs/event-modeling/`).
- A `make gate` quality gate and a GitHub Actions workflow that runs it on
  each push and pull request, and deploys GitHub Pages from each `vX.Y.Z`
  tag with a GitHub Release.

[Unreleased]: https://github.com/event-modeling-hcl/learn-event-modeling/compare/v0.4.0...HEAD
[0.4.0]: https://github.com/event-modeling-hcl/learn-event-modeling/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/event-modeling-hcl/learn-event-modeling/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/event-modeling-hcl/learn-event-modeling/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/event-modeling-hcl/learn-event-modeling/releases/tag/v0.1.0
