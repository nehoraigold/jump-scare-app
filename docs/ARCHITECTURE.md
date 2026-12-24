# Architecture

Owner: **architect**. Every PR must follow these rules. Reviewers reject PRs that break them.

## Principles

The goal is code that is **modular, encapsulated, easy to change, readable and testable**. Every rule below serves that goal.

### SOLID

- **Single responsibility.** A class has one reason to change. Selecting a movie, running a playback clock and firing haptics are three classes, not one.
- **Open/closed.** Extend behavior by adding implementations, not by editing `switch`/`if` chains. Example: a new alert type is a new `JumpScareAlert` implementation.
- **Liskov substitution.** Every implementation honors its interface's contract. Fakes in tests behave like the real thing.
- **Interface segregation.** Keep interfaces small and client-specific. Prefer `MovieReader` over a `MovieRepository` with fifteen methods.
- **Dependency inversion.** High-level code depends on abstractions. Concrete implementations are created only in the composition root (`lib/main.dart` or `lib/app/`) and passed in through constructors.

### Interface-first

When adding a capability, write the abstract contract first (`abstract interface class`). Then write the tests against it, and only then the implementation. The contract lives with its consumer (the domain), not with its implementation.

### DRY

Every piece of knowledge has one home. Formatting, parsing, constants, theme values and JSON keys are each defined once. Two duplicates means extracting a shared piece. Do not wait for a third.

### Clean code

- **Names say what things are and do.** `PlaybackClock.elapsed`, not `currTime`. Booleans read as questions: `isPlaying`. Avoid abbreviations.
- **Small functions:** about 20 lines or fewer, one level of abstraction each, three parameters or fewer (use a parameter object beyond that).
- **Small files:** about 150 lines or fewer, **one public type per file**, with the file named after the type (`playback_clock.dart` → `PlaybackClock`).
- **Minimal comments.** Code explains *what*; a comment may explain *why* when the reason isn't obvious. No commented-out code, no `TODO`s without an issue number, no doc comments that restate the name.
- **No magic values.** Durations, sizes, colors and strings go in named constants or the theme.
- **Immutability by default:** `final` fields, `const` constructors, models that never change after creation.
- **Explicit errors.** No silent `catch`, no `print`. Failures are modeled (sealed result types or typed exceptions) and shown to the user.
- **Widgets are thin.** A widget renders state and forwards user intent. Logic lives in plain Dart classes that can be unit-tested without Flutter.

## Layers

```
lib/
  main.dart              # composition root: builds the object graph and calls runApp
  domain/                # pure Dart: models, interfaces (ports), business rules. No Flutter, no http.
  data/                  # implements domain interfaces: HTTP, JSON mapping, storage
  application/           # state holders (ChangeNotifier) that orchestrate domain interfaces
  ui/
    theme/               # design tokens and ThemeData. Owned by the designer.
    screens/             # one folder per screen
    components/          # reusable widgets
```

**Dependency rule:** `ui → application → domain ← data`. Nothing imports from `ui`. `domain` imports nothing from the other layers. A violation is a blocking review comment.

Platform side effects (time, haptics, network, storage) always sit behind a domain interface, so tests can substitute fakes.

## Current state: known violations

The code predates these rules. The architect turns each item into a `tech-debt` issue and removes it from this list when the fix is merged.

1. **Build is broken.** `lib/components/playback_component.dart` has `highlightColor: ,`, a syntax error. **P0.**
2. `test/widget_test.dart` is the template counter test and cannot pass against this app.
4. `AppState` mixes movie selection, the playback clock and haptics (breaks SRP). It depends on the concrete `Metronome` and `HapticFeedback` (breaks DIP), so it can't be tested. Playback state isn't reset when the movie changes.
5. Widgets reach `AppState` directly.
6. Duration formatting is duplicated in `jump_scare_tile.dart` and `utils.dart` (breaks DRY).
7. Dead code: `watch_movie_screen.dart` (entirely commented out), the unused `english_words` dependency.
8. `print` in `main_screen.dart`. `_MoviesScreenState` takes widget data through its constructor instead of `widget.`.
9. The folder layout doesn't match the layers above yet.

## Decisions (ADRs)

Record each significant decision as `### ADR-NNN: Title` with **Context / Decision / Consequences**, newest last.

### ADR-001: State management with `provider` + `ChangeNotifier`
**Context:** The app already uses `provider`. **Decision:** Keep it. State holders live in `application/` and receive their dependencies through constructors. **Consequences:** Simple and well known. Revisit if state becomes complex across screens.

### ADR-002: Backend URL is build-time configuration, HTTPS only
**Context:** The backend host was hard-coded (a temporary ngrok host over plain `http`). **Decision:** The base URL comes from `--dart-define=BACKEND_URL=https://<host>/`. The composition root validates it with `BackendUri.parse`: it must be absolute, use `https`, have a host, and have no query or fragment. A missing or invalid value fails fast at startup with a message naming `BACKEND_URL`. **Consequences:** No host is committed, and each build targets its backend explicitly. Local development against an `http://` backend needs a TLS tunnel. Relaxing HTTPS-only needs a new ADR.

### ADR-003: Ports report failures as sealed exception types
**Context:** Callers must handle every way a port can fail, and the UI must show a distinct message per failure. **Decision:** A port documents one `sealed` exception base (for example `MovieLoadFailure`) and its implementations translate every expected error into a subtype of it. Nothing else may escape, except `Error`s, which are bugs. Dart requires a sealed class's subtypes to live in the same library, so a sealed hierarchy may share one file. This is the only exception to "one public type per file". **Consequences:** `switch` over a failure is checked for exhaustiveness by the compiler, and adding a failure type breaks every switch that must handle it.
