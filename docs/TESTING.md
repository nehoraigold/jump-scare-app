# Testing

Owner: **qa-engineer**.

## Strategy

| Level | What it covers | Location | Tools |
|---|---|---|---|
| Unit | Domain rules, parsing, state holders (with fake clock and haptics) | `test/domain`, `test/data`, `test/application`, `test/app` | `flutter_test` |
| Widget | A screen or component reacting to state and user input | `test/ui` | `flutter_test` |
| Golden | The visual appearance of every screen and component state | `test/ui/**/goldens` | `matchesGoldenFile` |
| Integration | Critical end-to-end flows (pick a movie → watch → haptic fires) | `integration_test/` | `integration_test` (later) |

Rules:
- **Test behavior, not implementation.** Assert on outcomes through public interfaces.
- **Use fakes, not mocks.** Hand-written fakes implement the domain interfaces. They are reused across tests, live in `test/fakes/`, and follow the same code standards as `lib/`.
- **No real time, network or platform calls in tests.** Inject a fake clock, a fake movie source and fake haptics.
- Test names state the behavior: `'vibrates when playback reaches a jump scare'`.
- Every bug fix comes with a test that fails without the fix.

## Acceptance test cases

At the `needs-test-plan` stage, QA writes numbered cases on the issue:

```
AC-1  Given a movie with a scare at 00:00:05
      When playback reaches 00:00:05
      Then a haptic alert fires once
```

The developer implements each case as a test whose name includes its ID (`'AC-1: ...'`). On review, QA checks that every case exists and passes.

## CI gates (`.github/workflows/ci.yml`)

Every PR and every push to `main` runs:
0. `flutter pub get --enforce-lockfile` (fails if `pubspec.lock` can't satisfy `pubspec.yaml` with the pinned SDK. It doesn't check the lockfile's `sdks:` section: step 5 does.)
1. `dart format --set-exit-if-changed lib test tool`. Every top-level directory with committed Dart code must be in that list, and `test/tooling/format_scope_test.dart` enforces it.
2. `flutter analyze` (no warnings)
3. `flutter test --coverage`
4. `dart run tool/check_coverage.dart` (the coverage gate, see below)
5. Committed files are unchanged (`git status --porcelain` is empty). This fails if an earlier step rewrote or created a file, such as the lockfile's `sdks:` block or a Flutter migration of `analysis_options.yaml`.

**Toolchain:** every workflow installs Flutter **3.50.4**, pinned in `.github/actions/setup-flutter/action.yml` (why: #13). To bump it, open one dedicated PR that changes the version in that action, runs `flutter pub get`, `flutter analyze` and `flutter test` locally on the new version (for example with `fvm spawn <version>`), commits every file the tools rewrite (`pubspec.lock`, and any migration such as `analysis_options.yaml`), and updates the version named here and in `CLAUDE.md`. `test/tooling/toolchain_pin_test.dart` fails if the docs and the action disagree.

**Coverage gate:** after `flutter test --coverage`, CI runs `dart run tool/check_coverage.dart`, which fails when total line coverage of `lib/` is below `minimumLineCoveragePercent` in `tool/coverage/coverage_config.dart`, the only place it's defined. Run the same check locally:

```bash
flutter test --coverage && dart run tool/check_coverage.dart
```

- **Every file counts.** `test/tooling/coverage_imports_test.dart` imports every library in `lib/`, so a file no test touches counts as 0% instead of dropping out of the total. That test fails, naming the line to add or remove, when a `lib/` file is added, moved or deleted without updating its imports. Files with no executable lines (interfaces, enums, constants) don't appear in the report and don't affect the total.
- **Ratchet rule:** a PR that raises coverage raises the gate to the new floor (whole percent, rounded down) in the same PR. No PR lowers it. Lowering it needs the owner's approval through `needs-human`.
- **Exclusions:** only generated code may be listed in `excludedFromCoverage` (paths relative to `lib/`), with the reason in the PR that adds it.

## Release (CD)

*Not set up yet.* QA owns the plan. Signing credentials and store uploads stay behind a manual approval step and are never available to agents.
