# Contributing

Thank you for your help with Eve's workshop. This guide tells you how to
change the game and its event models.

One rule comes first: **the event model states what the game does, and the
code follows the model.** If you change a behavior, you change the model
before you change the code.

- [Set up](#set-up)
- [Find the right place for a change](#find-the-right-place-for-a-change)
- [Spec-driven development with AI agents](#spec-driven-development-with-ai-agents)
- [Change a behavior](#change-a-behavior)
- [Modeling practices](#modeling-practices)
- [Keep the model and the code in sync](#keep-the-model-and-the-code-in-sync)
- [Commits and pull requests](#commits-and-pull-requests)
- [Release a version](#release-a-version)

[AGENTS.md](AGENTS.md) holds the detailed build procedure for each slice. If
you work with an AI agent, the agent must follow that file. You are
responsible for each change that your agent makes.

## Set up

You need these tools:

| Tool | Version | Purpose |
| ---- | ------- | ------- |
| Dart SDK | 3.13.x | The locked packages do not resolve with Dart 3.14. |
| Jaspr CLI | 0.23.5 | `dart pub global activate jaspr_cli 0.23.5` |
| `emhcl` | 0.18.0 | `go install github.com/event-modeling-hcl/eventmodeling-hcl/cmd/emhcl@v0.18.0` |
| GNU Make | any | It runs the commands of this repository. |

Then run:

```sh
make deps    # get the Dart packages
make gate    # run each check that CI runs on the models and the code
make serve   # play the game on http://localhost:8080
```

`make help` lists all commands. To read a model as a diagram, run
`emhcl serve spec/eve_workshop.em.hcl`.

## Find the right place for a change

| Path | Content | Does it drive code? |
| ---- | ------- | ------------------- |
| `spec/eve_workshop.em.hcl` | The model of the game | Yes. It drives `lib/` and `test/`. |
| `spec/bike_repair_shop.em.hcl`, `_v2.em.hcl`, `_v3.em.hcl` | The three iterations of the shop model that the learner builds | No. The game shows them as lesson content. |
| `docs/event-modeling/` | The model of the event modeling method | No. It is documentation. |

Ask one question before you start: *does the change affect what the learner
can do, which content the learner sees, or which facts the game records?*

- **Yes:** it is a behavior change. Change `spec/eve_workshop.em.hcl` first.
- **No:** it is a change of the look or of the code structure, for example a
  color, an animation, or a refactoring. Do not change the model. The model
  describes the content of a screen, never its layout.
- **The code contradicts the model:** it is a bug. If the model is right,
  correct the code. If the model is wrong, it is a behavior change.

Open an issue before you start a large change or a new workflow. A small
correction needs no issue.

## Spec-driven development with AI agents

The fastest way to contribute is the repository's **Event Modeling-based
Spec-Driven Development** loop:

1. **Update the event model (`.em.hcl`)**: Use the Event Modeling HCL skills to
   edit `spec/eve_workshop.em.hcl` (and `spec/bike_repair_shop*.em.hcl` for
   lesson changes). Raise ambiguities as `hotspot` blocks, resolve them into
   `decision` blocks, validate with `make model-fmt` and `make model-validate`,
   and commit as `spec:`.
2. **Confirm the model is ready**: Blocking hotspots are closed, scenarios cover
   normal and failure cases, and changed workflows have `status = "planned"`.
3. **Translate workflows to `fmodel` vertical slices**: Use the Dart Event
   Modeling skills and [`fmodel`](https://pub.dev/packages/fmodel)
   ([`fmodel_dart`](https://github.com/dclimber/fmodel_dart)) to build one
   isolated slice per workflow under `lib/slices/<slice>/` with its tests in
   `test/slices/<slice>/`.
4. **Hook into the platform and UI**: Register the slice in
   `lib/composition/slice_registry.dart` and
   `lib/composition/workshop_controller.dart` (backed by
   `lib/platform/event_store/`), wire Jaspr components in `lib/ui/`, run
   `make gate`, set `status = "done"`, and commit as `feat: <Slice title>`.

Install the skills before you run the prompt:

- **Event Modeling HCL skills**:
  [event-modeling-hcl/event-modeling-hcl-plugin](https://github.com/event-modeling-hcl/event-modeling-hcl-plugin)
- **Dart Event Modeling skills**:
  [event-modeling-hcl/dart-event-modeling-skills](https://github.com/event-modeling-hcl/dart-event-modeling-skills)
- **Jaspr skills**: already included in [`.agents/skills/`](.agents/skills/)
- **FModel Dart library**: [`fmodel`](https://pub.dev/packages/fmodel)
  ([dclimber/fmodel_dart](https://github.com/dclimber/fmodel_dart))

Paste this prompt into your AI agent and replace the placeholder with your
request:

```text
Follow AGENTS.md to implement this change using Event Modeling-based Spec-Driven Development:

<describe what you want to add or change>

1. Update spec/eve_workshop.em.hcl (and spec/bike_repair_shop*.em.hcl if lesson
   content changes) with the event-modeling-hcl and eventmodeling-* skills.
2. Capture open questions as hotspot blocks and pause so I can resolve them into
   decision blocks. Mark affected workflows status = "planned", run
   make model-fmt and make model-validate, and commit the spec as spec:.
3. Once the event model is ready, translate each planned workflow one vertical
   slice at a time to Dart with fmodel using the Dart Event Modeling skills
   (map-*-hcl-to-code and fmodel-test-dsl) in lib/slices/ and test/slices/.
4. Hook each slice into lib/composition/slice_registry.dart,
   lib/composition/workshop_controller.dart, lib/platform/event_store/, and
   lib/ui/ (using .agents/skills/jaspr-*), run make gate, set status = "done",
   and commit as feat: <Slice title>.
```

## Change a behavior

In this repository, one workflow in the model is one slice in the code. Work
on one slice at a time.

1. **Create a branch** from `main`. For a slice, use the name
   `feature/<workflow>`.
2. **Read the workflow** in `spec/eve_workshop.em.hcl`. Read its
   description, its scenarios, its `field_source` blocks, its lifecycle
   transitions, and each `decision` and `hotspot` on it.
3. **Ask for approval if the workflow has a status.** A workflow with
   `status = "done"` is locked. Name the workflow and the change in an issue
   or in a draft pull request. A maintainer must agree before you change it.
   An approval for one workflow does not include other workflows.
4. **Change the model.** Set the status of the workflow to `"planned"`. Run
   `make model-fmt` and `make model-validate`. Commit the model alone, with
   the prefix `spec:`.
5. **Change the code and the tests** until they agree with the model. Then
   set the status to `"done"`. Commit the code, the tests, and the status
   together, with the prefix `feat:`.
6. **Run `make gate`.** If you changed the UI, also play the game from the
   first step to the last step.
7. **Open a pull request.**

You can also open a pull request that contains only a model change. Then the
workflow stays `"planned"`, and another person can build the slice later.

## Modeling practices

The validator finds errors of structure. It does not find errors of meaning.
These practices cover the part that only a person can judge.

### Events

- An event is a fact in the past tense: `fact_note_hung`, not
  `hang_fact_note`.
- An event records something that matters to the game. A click, a scroll, an
  animation, and a computed value are not events.
- A failure is an event only if the game records it, for example
  `answer_missed`. Each other failure is a rejection of the command.

### Commands and read models

- A command is an order in the present tense. One screen or one automation
  issues it.
- A command decides from the events of its stream. It does not decide from a
  read model.
- A read model answers one question. Write that question in the `question`
  attribute. Build the read model only from events.

### Fields

- Each field has a type. Use a `field_type` of the bounded context for a
  concept that occurs again.
- Each field has an origin. A field of an event comes from the command, from
  the system (`generated = true`), or from earlier events. A field of a read
  model comes from an event.
- If a value is derived and not copied, state the derivation in a
  `field_source` block.

### Scenarios

- Write one scenario for each case that has a different result: the normal
  case, each variant, and each rejection.
- Use real example values. `"Bike received"` is better than `"fact1"`.
- For a rejection, write the exact text that the learner sees:
  `then { error = "..." }`.
- For a read model, show how the view appears, changes, and disappears.

### Questions and decisions

- Do not guess a rule that nobody stated. Add an open `hotspot` with the
  question.
- When a person answers the question, record the answer as a `decision` with
  its `reason`. Then set the hotspot to `"resolved"`. Do not delete it.
- Keep the open hotspot `customer_declines_the_price` in
  `spec/bike_repair_shop.em.hcl`. It is a part of the lesson, and the game
  puts the question of the learner in its place.

### Structure

- Put each new workflow on the `board` at its place in the story, and in one
  `chapter`.
- If a command moves the session to another state, change the `lifecycle`
  too.
- Use the same name for the same thing. If you rename an element, change each
  reference, the code, and the tests in the same pull request.

### Results of the validator

- An error (for example `EM1xx`) stops the work. Correct the model first.
- A signal from `EM401` to `EM406` is a question to you. Examine it. If the
  model is right, explain the reason in the pull request. Do not change a
  correct model only to remove a signal.

## Keep the model and the code in sync

This rule applies on `main`: **if a workflow has `status = "done"`, its code
and its tests agree with it.** If they do not agree yet, the status is not
`"done"`.

Use this table for each change:

| If you change this | Then also change this |
| ------------------ | --------------------- |
| A workflow on the board | Its folder in `lib/slices/`, its tests, and its position in `lib/composition/slice_registry.dart` |
| A scenario | The test that has the scenario name, in a group that has the name of its `case` |
| A field of a command | `command.dart`, `dto.dart`, and `serialization.dart` of the slice |
| An event or a field of an event | `events.dart`, `serialization.dart`, and `event_tags.dart` in `lib/bounded_contexts/workshop/`, and each slice that uses the event |
| A field or the question of a read model | `state.dart`, `view.dart`, and `dto.dart` of the slice, and the UI that shows it |
| A state or a transition | `lifecycles.dart`, and the `decider.dart` of each command in the transition |
| `spec/bike_repair_shop.em.hcl` | The copy in `lib/slices/workshop_result/bike_repair_shop_model.g.dart` |
| Something that the learner notices | The `[Unreleased]` section of `CHANGELOG.md` |

### Compare the model before and after

`emhcl diff` shows the changed elements. Compare this list with the code
changes of your branch. Each changed element needs a change in the code or a
reason in the pull request.

```sh
git show origin/main:spec/eve_workshop.em.hcl > /tmp/base.em.hcl
emhcl diff /tmp/base.em.hcl spec/eve_workshop.em.hcl
```

### Check the copy of the bike repair shop model

`bike_repair_shop_model.g.dart` contains the text of
`spec/bike_repair_shop.em.hcl`. Only the question of the open hotspot is
different: the copy has `@@PINK@@` there. No tool writes the copy, and
`make gate` does not compare the files. After each change, run this command
in Bash. No output means that the files agree.

```sh
diff \
  <(sed 's/^\(  question *= \)"What happens when the customer declines the price?"$/\1"@@PINK@@"/' spec/bike_repair_shop.em.hcl) \
  <(sed -n '/^const String/,$p' lib/slices/workshop_result/bike_repair_shop_model.g.dart | sed '1d;$d')
```

### Do not break saved sessions

The browser keeps the events of a learner in `localStorage`. An old session
must work with new code. If the game cannot read one stored event, it starts
with an empty session, and the next event overwrites the old session.

- Do not rename or remove an event or a stored field.
- If you add a field to an event, the decoder must accept an event without
  that field. Add a test that reads the old JSON.
- If you cannot avoid a break, say so in the pull request and in
  `CHANGELOG.md`.

### If the code changed first

Sometimes a correction of the code adds a rule that the model does not state.
Do not leave the difference. Add the rule to the model as a `spec:` commit in
the same pull request. If you do not know the rule, add an open `hotspot`.

## Commits and pull requests

- A commit contains one change that works alone. It has at most 400 changed
  lines. Generated files and lockfiles do not count.
- Use one of these prefixes:

  | Prefix | Use |
  | ------ | --- |
  | `spec:` | A change of a model |
  | `feat:` | A slice or a new behavior |
  | `fix:` | A correction of the code |
  | `refactor:` | A new structure with the same behavior |
  | `docs:`, `chore:`, `ai:` | Documentation, tools, and agent files |

- Write the commit of a complete slice as `feat: <Slice title>`, for example
  `feat: Hang open question`. The build procedure in `AGENTS.md` finds the
  last build of a slice with this exact text.
- Maintainers merge with **Rebase and merge**. This keeps the `spec:` and
  `feat:` commits separate, and it does not change their titles.
- In the pull request, state what changes, why it changes, and which checks
  you ran.

Before you ask for a review, examine these points:

- [ ] `make gate` passes.
- [ ] The model contains each behavior change of the code.
- [ ] Each changed scenario has a test with its name.
- [ ] A maintainer approved each change of a `"done"` workflow.
- [ ] Each assumption is visible as a `hotspot` or in the pull request.
- [ ] An old saved session still works.
- [ ] `CHANGELOG.md` names each change that the learner notices.

A reviewer reads the model change first. If the model is wrong, the code
review waits.

## Release a version

This section is for maintainers. Each release is a `vX.Y.Z` git tag. Only a
release tag deploys the game to GitHub Pages.

1. Create a branch.
2. Run `make prepare-release version=vX.Y.Z`. It sets `version: X.Y.Z` in
   `pubspec.yaml`, moves the `[Unreleased]` entries of `CHANGELOG.md` into a
   new `## [X.Y.Z] - YYYY-MM-DD` section, and updates the links at the end of
   the file. It refuses a version that is not newer, a tag that exists, and
   an empty `[Unreleased]` section.
3. Run `make release-check` and `make gate`. Merge the pull request.
4. Tag the newest commit of `main`, and push the tag:

   ```sh
   git switch main && git pull --ff-only
   git tag "$(make -s version)"
   git push origin "$(make -s version)"
   ```

The workflow makes sure that the tag, `pubspec.yaml`, and `CHANGELOG.md`
agree. Then it runs the gate, deploys GitHub Pages, and publishes a GitHub
Release with the `CHANGELOG.md` section of the version. The `github-pages`
environment must allow deployments from tags that match `v*`.

## License

This project uses the [Apache License 2.0](LICENSE). If you submit a
contribution, you agree that this license applies to it.
