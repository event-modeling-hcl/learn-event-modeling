# Changelog

All notable changes to this project are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and the project uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
Each release is a `vX.Y.Z` git tag that matches the `version` in
`pubspec.yaml`.

## [Unreleased]

### Changed

- A new storybook art style with ink outlines and a sunlit palette: slate-blue
  walls, a wooden floor, and windows onto a blue sky, a meadow, and a castle.
- Redrawn characters. Eve shows the three sticky-note colors: green hair for
  read models, blue attire for commands, and an orange staff for events.

## [0.1.0] - 2026-12-16

### Added

- Eve's workshop, a browser game that teaches event modeling. The learner
  builds the event model of a bicycle repair shop with Eve, Rosa, and Idris
  in seven steps: Listen, Order, Decisions, Information, Rule, Open
  question, and Review.
- An illustrated workshop scene. Walk with the arrow keys or a click on the
  floor, listen to Rosa and Idris, and hang fact notes on the numbered
  places of the paper wall.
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

[Unreleased]: https://github.com/event-modeling-hcl/learn-event-modeling/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/event-modeling-hcl/learn-event-modeling/releases/tag/v0.1.0
