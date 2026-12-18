# AGENTS.md

This file guides AI agents and developers who work in this repository. It
states how you change code, how you turn an event model into Dart code, and
which skills you use for each task.

The rules come from three sources:

- The personal delivery rules in `~/.omp/AGENTS.md`.
- The build loop of the Eventmodelers Build Kits
  (`eventmodelers-cli/stacks/*/templates/build-kit/`), adapted from board
  slices to `.em.hcl` workflows.
- The [Dart Event Modeling skills](https://github.com/event-modeling-hcl/dart-event-modeling-skills)
  and the [Event Modeling HCL skills](https://github.com/event-modeling-hcl/event-modeling-hcl-plugin)
  (`event-modeling-hcl`, `eventmodeling-*`).

## What this repository is

`learn_event_modeling` is a pure Jaspr web app in client mode. The app
implements Eve's workshop, a game that teaches event modeling.

The following files are the sources of truth:

| Path | Role |
| ---- | ---- |
| `spec/eve_workshop.em.hcl` | The event model of the game. This model drives the Dart code in `lib/`. |
| `spec/bike_repair_shop.em.hcl`, `_v2.em.hcl`, `_v3.em.hcl` | The three iterations of the shop model that the learner builds in the game. They provide game content and do not drive code. |
| `docs/event-modeling/*.em.hcl` | The event model of the event modeling method itself. It is documentation. It drives code only when a person asks for it. |
| `Eve's workshop.html` | The HTML prototype of the game. Use it as evidence for the game model, not as a code template. |

All models use Event Modeling HCL v0.8.0. Use `emhcl` v0.18.0 or newer.

## Spec-driven development flow

This repository uses **Event Modeling-based Spec-Driven Development**. Every
behavior change starts in `.em.hcl` and moves into isolated Dart vertical
slices built with [`fmodel`](https://pub.dev/packages/fmodel)
([`fmodel_dart`](https://github.com/dclimber/fmodel_dart)):

1. **Update the event model first (`.em.hcl`)**: Edit
   `spec/eve_workshop.em.hcl` (and `spec/bike_repair_shop*.em.hcl` for lesson
   content) using the Event Modeling HCL skills. Capture open questions as
   `hotspot` blocks, resolve them into `decision` blocks with the contributor,
   mark affected workflows `status = "planned"`, and validate with
   `make model-fmt` and `make model-validate`. Commit as `spec:`.
2. **Wait until the spec is ready**: Do not write feature code while blocking
   hotspots stay open or scenarios are missing.
3. **Translate workflows to `fmodel` vertical slices**: Using the Dart Event
   Modeling skills, map each planned workflow (one at a time) into its own
   folder under `lib/slices/<slice>/` with Given-When-Then tests in
   `test/slices/<slice>/` (`fmodel-test-dsl`). Slices share only domain events
   and value types in `lib/bounded_contexts/` and never import each other.
4. **Hook into the platform and verify**: Register the slice in
   `lib/composition/slice_registry.dart` and
   `lib/composition/workshop_controller.dart` (backed by
   `lib/platform/event_store/`), wire any UI in `lib/ui/` using the bundled
   Jaspr skills, run `make gate` (plus `make pages` for UI changes), set
   `status = "done"`, and commit as `feat: <Slice title>`.

### Required skills and tools

- **Event Modeling HCL skills** (`event-modeling-hcl`, `eventmodeling-*`):
  [event-modeling-hcl/event-modeling-hcl-plugin](https://github.com/event-modeling-hcl/event-modeling-hcl-plugin)
- **Dart Event Modeling skills** (`map-event-model-hcl-to-code`,
  `map-state-change-hcl-to-code`, `map-state-view-hcl-to-code`,
  `map-automation-hcl-to-code`, `fmodel-test-dsl`):
  [event-modeling-hcl/dart-event-modeling-skills](https://github.com/event-modeling-hcl/dart-event-modeling-skills)
- **FModel Dart library**: [`fmodel`](https://pub.dev/packages/fmodel)
  ([dclimber/fmodel_dart](https://github.com/dclimber/fmodel_dart))
- **Jaspr skills** (`jaspr-*`): already bundled in [`.agents/skills/`](.agents/skills/)
- **CLI & spec**: [`emhcl`](https://github.com/event-modeling-hcl/eventmodeling-hcl)
  and [Event Modeling HCL spec](https://github.com/event-modeling-hcl/spec)

### Contributor prompt

Install the skills above, then give your AI coding agent this prompt:

```text
Follow AGENTS.md in this repository to implement the following change using
Event Modeling-based Spec-Driven Development:

<describe the feature or behavior change you want>

Workflow:
1. Inspect spec/eve_workshop.em.hcl (and spec/bike_repair_shop*.em.hcl if lesson
   content changes). Update the .em.hcl event model first using the
   event-modeling-hcl and eventmodeling-* skills.
2. Surface any missing rules or ambiguities as hotspot blocks and ask me to
   resolve them before coding. Record answers as decision blocks, close the
   hotspots, mark affected workflows status = "planned", run make model-fmt and
   make model-validate, and commit the model change as spec:.
3. Once the event model is ready, map each planned workflow one vertical slice
   at a time to Dart with fmodel using the Dart Event Modeling skills
   (map-*-hcl-to-code and fmodel-test-dsl) under lib/slices/<slice>/ and
   test/slices/<slice>/.
4. Hook each slice into lib/composition/slice_registry.dart,
   lib/composition/workshop_controller.dart, lib/platform/event_store/, and
   lib/ui/ (using .agents/skills/jaspr-*), run make gate (and make pages for UI
   changes), set status = "done", and commit as feat: <Slice title>.
```

## Code layout

The scaffold files in `lib/components/`, `lib/pages/`, and `lib/widgets/`
are placeholders from `jaspr create`. Replace them when slices arrive.

Generated domain code follows the layout of `map-event-model-hcl-to-code`:

```text
lib/
  bounded_contexts/<context>/api.dart   # events, value objects, lifecycle states, codecs
  platform/event_store/event_store.dart # the event store port
  composition/slice_registry.dart       # registers each slice module
  slices/<slice>/                       # one folder for each slice, all at one level
  ui/                                   # Jaspr UI components, SVG assets, and voice adapter
test/                                   # mirrors lib/
  support/domain/ support/application/  # shared fmodel test DSL, written once
```

Each folder has one owner:

- A slice imports the `api.dart` file of each bounded context that it uses.
  A slice never imports another slice.
- `bounded_contexts/` holds only the contracts that more than one slice
  uses.
- Domain code (`bounded_contexts/`, `slices/`) never imports Jaspr or
  Flutter.
- A Jaspr component loads a Flutter widget only through
  `FlutterEmbedView.deferred` and an `@Import.onWeb` import. See
  `lib/components/embedded_counter.dart`. Do not edit `*.imports.dart`
  files. `jaspr_builder` writes them.

## Branches, commits, and delivery

### Branches

- Start each work item on a new branch before you change files. For a
  slice, use `feature/<slice>`.
- Do not include unrelated changes or the work of another contributor.
- If the branch depends on another branch, state that dependency.

### Commits

- Each commit contains one self-contained change that is safe to deploy and
  to revert on its own.
- Include the implementation, the affected callers, and the related tests in
  the same commit.
- Include a real use of each new API. Do not commit unused abstractions.
- Keep refactoring in separate commits from feature changes and bug fixes.
  Small local cleanup is allowed.
- Use the commit prefixes of this repository: `feat: <Slice title>` for a
  slice, `spec:` for a model change, `fix:`, `refactor:`, `chore:`, and
  `ai:` for agent configuration and skills.
- Keep model changes (`spec:`) and code changes (`feat:`) in separate
  commits. The one exception is the `status` of the workflow that a slice
  commit builds.

### Vertical slices

A vertical slice delivers one observable behavior through every layer that
the behavior needs. In this repository, one slice is one HCL workflow. A
`state_view` workflow gives one slice for each read model.

- Plan the slices before you implement a large work item. Use
  `eventmodeling-planning-slices`.
- Split work by behavior, not by technical layer.
- Each slice is usable, or it stays hidden behind a feature flag. Do not
  expose incomplete behavior.
- A preparatory commit is allowed if it keeps the application working. The
  shared contracts in `lib/bounded_contexts/` and `lib/platform/` are a
  typical preparatory commit.

### Size limit

- A commit changes at most 400 lines: added plus deleted lines, including
  tests, configuration, and documentation.
- Generated files, lockfiles, and whole-file deletions do not count. Name
  them in the commit description. Generated files are tool output, for
  example `*.imports.dart` and `pubspec.lock`. Code that an agent writes with
  a skill counts.
- Prefer much smaller commits. Many files or a complex change make a commit
  large even under 400 lines.
- If a change exceeds the limit, redesign the split. Do not omit tests,
  compress code, or commit broken intermediate states.

### Descriptions

- State what changes, why it changes, and which checks ran with which
  result.
- State dependencies, deployment requirements, and rollback risks.

### Communication

- Agents write every reply, question, plan, and progress report in Attempto
  Controlled English (ACE).
- Keep code, commands, identifiers, file paths, URLs, and quotations
  verbatim.

## Checks

Run `make gate` before each commit. It executes:

```sh
emhcl validate spec/eve_workshop.em.hcl
emhcl validate spec/bike_repair_shop.em.hcl
emhcl validate docs/event-modeling
emhcl fmt --check spec/eve_workshop.em.hcl     # fmt takes one path per call
emhcl fmt --check spec/bike_repair_shop.em.hcl
emhcl fmt --check docs/event-modeling
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart test
```

- During slice work, run the tests of the slice first:
  `make test-slice SLICE=<slice>` (or `dart test test/slices/<slice>/`).
- If a UI change touches Jaspr code or `web/` assets, also run `make pages`
  (or `make ci`) and inspect the page in a browser (`make serve` or
  `make preview`, port 8080).
- An `emhcl validate` error stops all code work. A warning (for example
  `EM402`, `EM403`, `EM406`) does not stop code work. Report it, and fix it
  only in a `spec:` commit.
- Add or update tests for each logic change, including the relevant failure
  cases.
- Do not commit with failing checks. Do not disable checks or weaken
  assertions.
- If no tests cover the change, state that gap and run the static checks.

## From event model to code

The model is the desired state. The code follows the model. This rule
replaces the `slice.json` rule of the Build Kit: every command field, event
field, read-model field, event name, command name, rule, and scenario comes
from the `.em.hcl` model. Do not invent, assume, or guess any field or rule
that the model does not state.

Never implement a slice by hand. Use the skill for its workflow kind, and
follow that skill completely.

### Build one slice

Build exactly one slice in each iteration. Then stop.

1. Create the branch `feature/<slice>` from `main`.
2. Run `emhcl validate` on the model. If it reports an error, stop and
   report the error.
3. Select the slice. Take the workflow that the person names. If the person
   names no workflow, take the first workflow in board order with
   `status = "planned"`. If no workflow is planned, report that and stop.
4. Read the workflow, its chapter description, its lifecycle, its scenarios,
   and the hotspots, evidence, and decisions that are attached to it. A
   chapter or workflow description that states rules or an
   `Implementation Guidelines` section is a requirement.
5. Make sure that the shared code exists:
   `lib/bounded_contexts/<context>/api.dart` for each bounded context of the
   workflow, `lib/platform/event_store/event_store.dart`, and the test DSL
   in `test/support/`. If a part is missing, use
   `map-event-model-hcl-to-code` (steps 1 to 3) and `fmodel-test-dsl` first,
   in a preparatory commit.
6. Run the baseline gate. See [Baseline gate](#baseline-gate).
7. Use the slice skill for the workflow kind:

   | Workflow kind | Skill | Slice folder |
   | ------------- | ----- | ------------ |
   | `state_change` | `map-state-change-hcl-to-code` | `lib/slices/<workflow>/` |
   | `state_view` | `map-state-view-hcl-to-code` | `lib/slices/<readmodel>/` |
   | `automation`, internal events only | `map-automation-hcl-to-code` (Saga slice) | `lib/slices/<workflow>/` |
   | `automation` that consumes an event of an `external = true` context | `map-automation-hcl-to-code` (translation slice) | `lib/slices/<workflow>/` |

8. Register the slice module in `lib/composition/slice_registry.dart`.
9. Compare the code with the model. Each command field, event field,
   read-model field, and scenario must have an equivalent in the code. Each
   scenario must have one executable test. Remove each field that the model
   does not state. Do this also when the slice was `done` before and is
   `planned` again.
10. If the slice has a screen, connect it to the UI. Use `fmodel_bloc` to
    connect a Decider, View, or aggregate to a Bloc or Cubit. A Bloc event
    is a UI intent and maps to an fmodel command, never to a domain event.
    Use the `jaspr-*` skills for Jaspr components.
11. Run the [checks](#checks).
12. Set `status = "done"` on the workflow with `eventmodeling-planning-slices`.
13. Commit everything as `feat: <Slice title>`.
14. Record each reusable learning in [Learnings](#learnings).
15. Report the slice folder names that the collision rule changed, the field
    mappings that no `field_source` states, the lifecycle gaps, the open
    hotspots on the slice, and each assumption that you made.

### Baseline gate

The gate prevents a full rebuild when the model did not change. It replaces
`build-baseline check` of the Build Kit.

1. Find the last commit of the slice:

   ```sh
   git log -1 --format=%H --grep='^feat: SLICE_TITLE$'
   ```

   Replace `SLICE_TITLE` with the title of the workflow.

2. If a commit exists, compare the model at that commit with the current
   model. `emhcl diff` takes two paths, so write the old model to a
   temporary file first:

   ```sh
   git show COMMIT:spec/eve_workshop.em.hcl > /tmp/base.em.hcl
   emhcl diff /tmp/base.em.hcl spec/eve_workshop.em.hcl
   ```

3. Act on the result:
   - No line names the workflow, its events, or its field types: the slice
     is unchanged. Do not rebuild. Run the slice tests and finish.
   - Lines name the workflow or the elements that it uses: change exactly
     those elements in the code. Leave the rest of the slice as it is.
   - No commit exists: compare the whole workflow with the code, field by
     field.

### Ambiguity and blocked slices

- Make a reasonable assumption and build the slice. Take the most sensible
  reading of the workflow, its scenarios, and the chapter. Write each
  assumption as a one-line code comment, and report it.
- Ambiguity alone never stops a slice. Stop only if nothing runnable can be
  built, even with sensible assumptions. Then use
  `eventmodeling-asking-business-questions` to add an open `hotspot` on the
  element, set `status = "blocked"` on the workflow, and commit that as
  `spec:`.
- If the code shows that the model is wrong or incomplete, do not edit the
  model in the slice commit. Record a hotspot with `kind = "request"` and
  report it.
- If someone changes generated code by hand, use
  `eventmodeling-detecting-code-drift` to bring the change back into the
  model.

## Skills

Read the `SKILL.md` file of a skill before you use it. Each skill states its
inputs, its steps, and the parts that it may write.

### Event Modeling HCL

Source: [event-modeling-hcl/event-modeling-hcl-plugin](https://github.com/event-modeling-hcl/event-modeling-hcl-plugin).

Use `event-modeling-hcl` for all `.em.hcl` syntax, references, scenarios,
diagnostics, and `emhcl` commands. Each `eventmodeling-*` skill writes one
model part. Use the skill that owns the part:

| Task | Skill |
| ---- | ----- |
| Build or continue a whole model, find what it still needs | `eventmodeling-orchestrating-workflow` |
| Plan or run a live workshop | `eventmodeling-facilitating-workshop` |
| Collect facts from a document or image | `eventmodeling-extracting-document-facts` |
| Collect evidence from existing code | `eventmodeling-reading-code-evidence` |
| List roles, systems, and teams | `eventmodeling-cataloging-roles` |
| Brainstorm business events | `eventmodeling-brainstorming-events` |
| Group journeys into chapters | `eventmodeling-grouping-chapters` |
| Order the steps of a chapter | `eventmodeling-plotting-timeline` |
| Sketch screens | `eventmodeling-storyboarding-screens` |
| Give a stream one identity | `eventmodeling-bounding-streams` |
| Map states and moves of a stream | `eventmodeling-mapping-lifecycles` |
| Derive commands | `eventmodeling-deriving-commands` |
| Derive read models | `eventmodeling-deriving-read-models` |
| Design an automation and its todo list | `eventmodeling-designing-automation-chains` |
| Map facts of another team or system | `eventmodeling-translating-external-events` |
| Write command scenarios | `eventmodeling-writing-command-scenarios` |
| Write read-model scenarios and storylines | `eventmodeling-writing-read-model-scenarios` |
| Audit the model against the rules | `eventmodeling-auditing-model-rules` |
| Audit the origin and use of each field | `eventmodeling-auditing-field-lineage` |
| Measure scenario coverage | `eventmodeling-measuring-scenario-coverage` |
| Stress test a chapter | `eventmodeling-stress-testing-model` |
| Write open questions | `eventmodeling-asking-business-questions` |
| Apply answers to open questions | `eventmodeling-applying-answers` |
| Apply free review comments | `eventmodeling-applying-feedback` |
| Show what a planned change touches | `eventmodeling-assessing-change-impact` |
| Explain an existing flow | `eventmodeling-explaining-flow` |
| Trace one value through the model | `eventmodeling-tracing-data-journey` |
| List slices, dependencies, and status | `eventmodeling-planning-slices` |
| Assign owner teams | `eventmodeling-assigning-ownership` |
| Estimate delivery time | `eventmodeling-estimating-delivery` |
| Summarize a chapter | `eventmodeling-writing-chapter-summary` |
| Find code changes that the model misses | `eventmodeling-detecting-code-drift` |

### From model to Dart

Source: [event-modeling-hcl/dart-event-modeling-skills](https://github.com/event-modeling-hcl/dart-event-modeling-skills)
(targets [`fmodel`](https://pub.dev/packages/fmodel) /
[`fmodel_dart`](https://github.com/dclimber/fmodel_dart)).

| Task | Skill |
| ---- | ----- |
| Shared contracts, event store port, slice registry, whole-model generation | `map-event-model-hcl-to-code` |
| One `state_change` slice | `map-state-change-hcl-to-code` |
| One read model of a `state_view` workflow | `map-state-view-hcl-to-code` |
| One `automation` slice, saga or translation | `map-automation-hcl-to-code` |
| Shared Given/When/Then test helpers, once per package | `fmodel-test-dsl` |
| Connect fmodel code to a Bloc or Cubit | `fmodel_bloc` |
| Bloc and Cubit patterns in Flutter widgets | `flutter-bloc` |

### Dart, Jaspr, and Flutter

| Task | Skill |
| ---- | ----- |
| Write unit tests | `dart-add-unit-test` |
| Run `dart analyze` and `dart fix` | `dart-run-static-analysis` |
| Use switch expressions and patterns | `dart-use-pattern-matching` |
| Fix a failed `pub get` | `dart-resolve-package-conflicts` |
| Fix a runtime error | `dart-fix-runtime-errors` |
| Collect coverage | `dart-collect-coverage` |
| Mock an external dependency | `dart-generate-test-mocks` |
| Jaspr components and HTML | `jaspr-fundamentals` (in `.agents/skills/`) |
| Styles in Dart | `jaspr-styling` |
| JavaScript interop | `jaspr-js-interop` |
| Convert HTML to Jaspr, for example the prototype | `jaspr-convert-html` |
| Pre-rendering and hydration | `jaspr-pre-rendering-and-hydration` (only if the mode changes from `client`) |
| Test first for a feature or a bug fix | `test-driven-development` |

## Learnings

Add one line for each reusable learning: a codebase pattern, a gotcha, or a
command that works or fails. Do not add slice details or facts that the code
or the git log already shows. Remove a line when it becomes wrong.

- `emhcl fmt --check` accepts one file or one folder in each call.
- `emhcl diff` compares two paths. Write the base revision with
  `git show REV:PATH` to a temporary file first.
- `jaspr_builder 0.23.5` pins `analyzer ^12.1.0`, so keep `test: ^1.31.1`
  until `jaspr_builder` upgrades to `analyzer 13+`. The same pin holds
  `build_web_compilers` below 4.8.11, which needs Dart < 3.14, so CI pins
  Dart 3.13.7 instead of `stable`.
- Only a `vX.Y.Z` tag deploys GitHub Pages. `make release-check REF=<tag>`
  checks the tag against `pubspec.yaml` and `CHANGELOG.md`, and the
  `github-pages` environment must allow tags `v*`.
- `jaspr build` and `jaspr serve` accept `--dart-define`. The Makefile
  passes `APP_VERSION=v<pubspec version>` to both.
- `make pages` stages only the static web assets (`index.html`,
  `main.client.dart.js`, `styles.css`, `favicon.ico`, `fonts/`, `.nojekyll`)
  into `build/pages/` so `.dart_tool/` and `packages/` are not published.
