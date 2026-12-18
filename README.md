# Eve's workshop

Eve's workshop is a browser game that teaches
[event modeling](https://eventmodeling.org/). You build the event model of a
bicycle repair shop, and you write no code.

**Play the game: <https://event-modeling-hcl.github.io/learn-event-modeling/>**

## What you do in the game

Eve asks the questions. Rosa owns the shop, and Idris is her mechanic. You
listen to them, and you hang notes on a paper wall across ten steps and three
iterations:

1. **Listen:** find the facts (events) in the words of Rosa and Idris.
2. **Order:** hang the facts on the wall in time order.
3. **Decisions:** connect screens and actors to commands and read models.
4. **Information:** check where every displayed field comes from.
5. **Rule:** write the Given-When-Then rule that protects Rosa's money.
6. **Automations:** add an automated action and a translation read model.
7. **Open question:** hang a pink hotspot note for a thing that nobody knows.
8. **Review:** repeat the topics that were difficult and inspect the blueprint.
9. **Iter 2:** apply customer feedback by updating a single isolated slice.
10. **Iter 3:** delete an obsolete slice (keeping its history in the Event Store) and add new slices to close the open question.

At the end, you can copy the finished model as an `.em.hcl` file. The browser
saves your progress, so you can continue after a reload. Press `?` in the game
to see the controls.

## The game is an event model too

The game uses the method that it teaches. Its own event model states each
behavior, and the code follows that model. One workflow in the model is one
vertical slice in the code.

| Path | Content |
| ---- | ------- |
| [`spec/eve_workshop.em.hcl`](spec/eve_workshop.em.hcl) | The event model of the game. It drives the code. |
| [`spec/bike_repair_shop.em.hcl`](spec/bike_repair_shop.em.hcl) (`_v2`, `_v3`) | The three iterations of the shop model that you build in the game. |
| [`docs/event-modeling/`](docs/event-modeling/) | An event model of the event modeling method. |
| `lib/slices/` | One isolated vertical slice folder for each workflow (`fmodel`). |
| `lib/bounded_contexts/` | The events and value types that slices share. |
| `lib/platform/event_store/` & `lib/composition/` | Event store port, slice registry, and game controller. |
| `lib/ui/` | The [Jaspr](https://jaspr.site/) components of the scene and the panels. |
| `test/` | The tests. Each scenario of the game model has a test with its name. |

To compare a scenario with its code, read the `hang_open_question` workflow
in the game model. Then read
[`lib/slices/hang_open_question/`](lib/slices/hang_open_question/) and
[its tests](test/slices/hang_open_question/).

The models use
[Event Modeling HCL](https://github.com/event-modeling-hcl/eventmodeling-hcl)
v0.8.0. To see a model as a diagram, install `emhcl` and run:

```sh
emhcl serve spec/eve_workshop.em.hcl
```

## How this app is built (Spec-Driven Development)

This app is maintained with **Event Modeling-based Spec-Driven Development**.
You change the event model first, and only then translate ready workflows into
isolated Dart vertical slices powered by [`fmodel`](https://pub.dev/packages/fmodel)
([`fmodel_dart`](https://github.com/dclimber/fmodel_dart)):

1. **Update the `.em.hcl` spec**: Edit `spec/eve_workshop.em.hcl` (and
   `spec/bike_repair_shop*.em.hcl` for lesson content) with the Event Modeling
   HCL skills. Raise unclear rules as `hotspot` questions, resolve them into
   `decision` blocks, validate with `make model-validate`, and mark changed
   workflows `status = "planned"`.
2. **Generate Dart vertical slices with `fmodel`**: Once the model is ready, use
   the Dart Event Modeling skills to translate each planned workflow into an
   isolated slice in `lib/slices/<slice>/` with its Given-When-Then tests.
   Slices talk only through domain events in `lib/bounded_contexts/`.
3. **Hook into the platform and UI**: Wire the slice into
   `lib/composition/slice_registry.dart`, `lib/composition/workshop_controller.dart`,
   the Event Store port (`lib/platform/event_store/`), and `lib/ui/` (Jaspr),
   then run `make gate` to get a ready-to-use app.

### Skills to install

- **Event Modeling HCL skills** (`event-modeling-hcl`, `eventmodeling-*`):
  [event-modeling-hcl/event-modeling-hcl-plugin](https://github.com/event-modeling-hcl/event-modeling-hcl-plugin)
- **Dart Event Modeling skills** (`map-*-hcl-to-code`, `fmodel-test-dsl`):
  [event-modeling-hcl/dart-event-modeling-skills](https://github.com/event-modeling-hcl/dart-event-modeling-skills)
- **Jaspr skills** (`jaspr-*`): already in this repo under [`.agents/skills/`](.agents/skills/)
- **FModel Dart library**: [`fmodel`](https://pub.dev/packages/fmodel)
  ([dclimber/fmodel_dart](https://github.com/dclimber/fmodel_dart))

### Prompt to contribute a feature

Install the skills above, paste this prompt into your AI coding agent, and fill
in what you want:

```text
Follow AGENTS.md to implement this change with Event Modeling-based Spec-Driven Development:

<describe the feature or change you want>

1. Update spec/eve_workshop.em.hcl (and spec/bike_repair_shop*.em.hcl if lesson
   content changes) using the event-modeling-hcl and eventmodeling-* skills.
2. Surface open questions as hotspot blocks, ask me to close them into decision
   blocks, set affected workflows to status = "planned", validate with
   make model-fmt and make model-validate, and commit as spec:.
3. Once the event model is ready, map each planned workflow to an isolated Dart
   vertical slice with fmodel using the Dart Event Modeling skills
   (map-*-hcl-to-code, fmodel-test-dsl) in lib/slices/ and test/slices/.
4. Hook the slice into lib/composition/slice_registry.dart,
   lib/composition/workshop_controller.dart, lib/platform/event_store/, and
   lib/ui/ (using .agents/skills/jaspr-*), run make gate, set status = "done",
   and commit as feat: <Slice title>.
```

## Run the game on your computer

You need Dart 3.13.x, the Jaspr CLI 0.23.5, and GNU Make.

```sh
dart pub global activate jaspr_cli 0.23.5
make deps
make serve
```

Then open <http://localhost:8080>. These commands are useful during
development:

| Command | Result |
| ------- | ------ |
| `make gate` | Runs each check of the models and the code. It also needs `emhcl` 0.18.0. |
| `make test-slice SLICE=wall` | Runs the tests of one slice. |
| `make preview` | Builds the game and serves the files that GitHub Pages gets. |
| `make help` | Lists all commands. |

## Contribute

Read [CONTRIBUTING.md](CONTRIBUTING.md) first. It explains the setup, the
modeling practices, and how the model and the code stay in sync. It also
contains the release procedure. AI agents follow [AGENTS.md](AGENTS.md).
[CHANGELOG.md](CHANGELOG.md) lists the changes of each version.

## License

[Apache License 2.0](LICENSE)
