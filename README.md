# Eve's workshop

Eve's workshop is a browser game that teaches
[event modeling](https://eventmodeling.org/). You build the event model of a
bicycle repair shop, and you write no code.

**Play the game: <https://event-modeling-hcl.github.io/learn-event-modeling/>**

## What you do in the game

Eve asks the questions. Rosa owns the shop, and Idris is her mechanic. You
listen to them, and you hang notes on a paper wall. The game has seven steps:

1. **Listen:** find the facts in the words of Rosa and Idris.
2. **Order:** hang the facts on the wall in time order.
3. **Decisions:** name the decision and the role before each fact.
4. **Information:** find where a piece of information comes from.
5. **Rule:** write the rule that protects Rosa's money.
6. **Open question:** hang a note for a thing that nobody knows.
7. **Review:** repeat the topics that were difficult.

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
| [`spec/bike_repair_shop.em.hcl`](spec/bike_repair_shop.em.hcl) | The model that you build in the game. |
| [`docs/event-modeling/`](docs/event-modeling/) | An event model of the event modeling method. |
| `lib/slices/` | One folder for each slice. |
| `lib/bounded_contexts/` | The events and the value types that the slices share. |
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
