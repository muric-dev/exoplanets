# AGENTS.md

Exoplanets: a small Flutter example app (iOS and Android) that lists the exoplanets closest to
Earth from the NASA Exoplanet Archive. It works offline first. It is not a production app: prefer
the straightforward solution, and leave out edge cases nobody asked for.

## Stack

- Flutter 3.47.9, Dart ^3.13, no FVM. Riverpod with manual providers (no `@riverpod` codegen),
  Drift for storage, Patrol for E2E: built on Bitrise with the `flutter-build-patrol` step and run on
  Firebase Test Lab.
- Ignore Bloc advice from plugins and reviewers.

## Gates, in this order

1. `dart format --output=none --set-exit-if-changed lib test`
2. `flutter analyze`
3. `vaixell check .`
4. Unit and widget tests: the Very Good CLI MCP `test` tool. `flutter test` is blocked in Bash.

One-time setup for gate 3: `dart pub global activate vaixell_cli 0.1.0-dev.4`, then
`dart pub get -C tool/architecture_rules`.

## Slices

- Work ships as thin vertical slices. Each one is a minimal version that a user can see working,
  and one commit. Don't build ahead for a later slice.
- Before the code: `/plan-slice`, a plan of at most 10 lines in chat (what the user will see, files,
  tests, what is left out). Wait for approval. Trivial fixes don't need a plan.
- If the same check still fails after three attempts to fix it, stop and show the user its output.
- After the code: `/prove-slice`. Wingspan and review agents run only when the user asks.

## Architecture (import rules enforced by vaixell, in `tool/architecture_rules`)

- `lib/<feature>/` holds `views/`, `widgets/`, `providers/`, `data/` and `models/`. Create a folder
  only when it has a file.
- Dependencies point inward: views and widgets → providers → data. `models/` imports no other layer.
- Only `data/` and `common/` import Drift or Dio. Database rows and JSON never leave `data/`.
- `lib/common/` is shared code and never imports a feature.
- Offline first: screens read from Drift, and the network only refreshes Drift. A failed refresh
  never hides data the user already has.
- Providers are top-level finals in `providers/`. State that changes lives in a `Notifier` or
  `AsyncNotifier`. Raw service errors (such as `ORA-` text) go to logs, never to the user.
- The widget that shows a state watches it, as low in the tree as it can. In `build`, `ref.read` only
  goes inside a callback, as `ref.read(provider.notifier).action()` (vaixell checks it).
- Fixed numbers, durations and addresses go in the feature's `constants.dart`, with a name and a
  comment. There is no global constants file.
- Every public class and provider has a `///` comment that says what the name can't: why it exists,
  a limit or a surprise. vaixell rejects missing comments and those that only repeat the name.
- `*.g.dart` isn't in git: `dart run build_runner build` writes it, after a clone or a change to a
  Drift table or a JSON class.
- A ternary goes above, in a variable named `effective…` (`effectiveDistance`), not inside a call, a
  list or a string (vaixell checks it). After a `=>` it may stay: don't restructure code to move it.
- Guard clauses first: discard the short cases with an early `return`, and leave the main case last,
  without nesting it in an `if` or an `else`.
- No interfaces, wrappers or shared code for cases that don't exist yet.

## UI

- Import Material from `package:material_ui/material_ui.dart`.
- Colours, text styles and spacing come from the theme. User-facing text comes from
  `lib/l10n/arb/` in English and Spanish. `lib/l10n/gen/` is generated: never edit it.
- Widgets that tests touch have a key from the feature's `keys.dart`.

## Tests

- Test the main layers of each feature: the repository (in-memory Drift, fake network), the
  notifier (repository overridden) and the screen. Cover the main path and the failure a user would
  notice. Don't test getters, `copyWith`, generated code or theme values, and don't chase coverage.
- Each test follows one path, without `if`s, and its description says what the user achieves.
- Interactions go through robots: one per screen, in `test/robots/<screen>_robot.dart`, with
  methods named after what the user does or sees (`openPlanet`, `expectOfflineNotice`). Tests don't
  use finders directly.
- A robot takes a `PatrolTester`, so widget tests and Patrol flows share it.
- Add or change a Patrol flow only when the slice changes a user journey. Patrol flows live in
  `patrol_test/` (vaixell checks it) and never run through `flutter test`.

## Evidence

- Never say "done" or "passing" without the command and the result you saw. Write what you didn't
  run as "not verified: <why>".
- A review finding states file:line, the input that breaks and the wrong result. The user picks
  which findings to fix.

## Ask first

- A new dependency, or anything new in `lib/common/`.
- Any change that loosens a guardrail: lint or architecture rules, hooks, ignore comments, or an
  existing test changed so that new code passes.

## Git

- The user owns git: never stage, commit, push, stash, reset or check out files. Reading is fine.
- Draft commit messages as `type(scope): <gitmoji> summary.`
- Never bypass the pre-commit hook. When it blocks, show its output and fix the cause.
