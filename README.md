# learn_event_modeling

A new Jaspr project

## Running the project

Run your project using `jaspr serve`.

The development server will be available on `http://localhost:8080`.

## Building the project

Build your project using `jaspr build`.

The output will be located inside the `build/jaspr/` directory.

## Releasing a version

Each release of the game is a `vX.Y.Z` git tag. Only a release tag deploys
GitHub Pages. The How to play guide shows the version of the build.

1. Set `version: X.Y.Z` in `pubspec.yaml`.
2. Move the `[Unreleased]` entries of `CHANGELOG.md` into a new
   `## [X.Y.Z] - YYYY-MM-DD` section.
3. Run `make release-check` and `make gate`, and merge to `main`.
4. Tag the merge commit and push the tag:

   ```sh
   git tag "$(make -s version)"
   git push origin "$(make -s version)"
   ```

The workflow checks that the tag, `pubspec.yaml`, and `CHANGELOG.md` agree,
runs the gate, deploys GitHub Pages, and publishes a GitHub Release with the
`CHANGELOG.md` section of the version. The `github-pages` environment must
allow deployments from tags that match `v*`
(Settings → Environments → github-pages → Deployment branches and tags).
