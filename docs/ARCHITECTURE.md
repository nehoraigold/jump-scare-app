# Architecture

Owner: **architect**. Every PR must follow these rules. Reviewers reject PRs that break them.

This doc holds only current rules and the target design. Decisions are recorded in tech plans and PRs, and a lasting one becomes one line here ending with `(why: #N)` (why: #40).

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
- **Small files:** 150 lines or fewer (checked by test), **one public type per file**, with the file named after the type (`playback_clock.dart` → `PlaybackClock`).
- **Minimal comments.** Code explains *what*; a comment may explain *why* when the reason isn't obvious. No commented-out code, no `TODO`s without an issue number, no doc comments that restate the name.
- **No magic values.** Durations, sizes, colors and strings go in named constants or the theme.
- **Immutability by default:** `final` fields, `const` constructors, models that never change after creation.
- **Explicit errors.** No silent `catch`, no `print`. Failures are modeled (sealed result types or typed exceptions) and shown to the user.
  - A port reports failures as one `sealed` exception base that its implementations translate every expected error into. The subtypes share the base's file, the only exception to one public type per file (why: #4).
- **Widgets are thin.** A widget renders state and forwards user intent. Logic lives in plain Dart classes that can be unit-tested without Flutter.

### Lint baseline

The lint baseline is `flutter_lints` 6 (`lints` 6.x `recommended` plus the Flutter rules), included from `analysis_options.yaml`. Fix findings in code; never add `// ignore:` lines or disable a rule without a tech plan. Stricter rules come in #22 (why: #16).

## Layers

```
lib/
  main.dart              # composition root: builds the object graph and calls runApp
  app/                   # composition root helpers next to main.dart; may import every layer
  domain/                # pure Dart: models, interfaces (ports), business rules. No Flutter, no http.
  data/                  # implements domain interfaces: HTTP, JSON mapping, storage
  application/           # state holders (ChangeNotifier) that orchestrate domain interfaces
  ui/
    theme/               # design tokens and ThemeData. Owned by the designer.
    screens/             # one file per screen; a folder only when it has private widgets
    components/          # reusable widgets
    navigation/          # tabs (AppDestination) and pushed routes (MovieRoute)
```

**Dependency rule:** `ui → application → domain ← data`. Nothing imports from `ui`. `domain` imports nothing from the other layers. A violation is a blocking review comment.

test/architecture_test.dart enforces the dependency rule and a 150-line limit on every lib/ file; lib/ holds only domain/, data/, application/, ui/, app/ and main.dart, and only app/ and main.dart may import every layer (why: #18).

Screens below the shell open as routes pushed on the root `Navigator`, never by swapping widgets in place, and bottom-navigation tabs are a list of `AppDestination`s, never a `switch` (why: #20).

State holders in `application/` are `ChangeNotifier`s exposed with `provider`, and get their dependencies through constructors (why: #2).

The composition root injects a factory for each collaborator a state holder owns and disposes, so a remounted provider never receives a disposed instance (why: #18).

Platform side effects (time, haptics, network, storage) always sit behind a domain interface, so tests can substitute fakes.

Elapsed playback time comes from a monotonic clock behind `PlaybackClock`. Ticks only trigger re-evaluation, and `PlaybackController` alerts for every jump scare crossed since its last check (why: #5).

## System

The app is a client only. Movie data comes from `assets/movies.json`, bundled with the app, or from a separate backend when the build sets `BACKEND_URL` (why: #37). Everything that touches the platform (network, assets, time, haptics) sits behind a domain interface.

```mermaid
flowchart LR
    viewer([Viewer in a dark theater])
    subgraph device[Phone or browser]
        app[Jump Scare Alert<br/>Flutter app]
        bundled[(assets/movies.json<br/>bundled in the app)]
        haptics[[Vibration motor]]
    end
    backend[(Movie backend<br/>separate repo)]
    config{{"BACKEND_URL (optional)<br/>--dart-define at build time"}}

    viewer -- picks a movie, starts the timer --> app
    app -- reads when BACKEND_URL is unset --> bundled
    app -- GET /movies over HTTPS --> backend
    backend -- JSON: movies and jump scare times --> app
    app -- vibrates at each jump scare --> haptics
    haptics -. feels it .-> viewer
    config -. configures .-> app
```

Movie data source is chosen at build time in the composition root: a blank `BACKEND_URL` reads the bundled `assets/movies.json`, and a set but invalid value fails fast instead of falling back to bundled data (why: #37).

The backend URL is build-time configuration (`--dart-define=BACKEND_URL`), checked by `BackendUri.parse` at startup: HTTPS only, absolute, with a host, and no query or fragment. A set but invalid value fails fast (why: #4).

### Target layers

```mermaid
flowchart TB
    main[main.dart and app/<br/>composition root]
    subgraph ui[ui]
        screens[screens/]
        components[components/]
        theme[theme/]
    end
    application[application<br/>ChangeNotifier state holders]
    domain[domain<br/>models, ports, rules<br/>pure Dart]
    data[data<br/>HTTP, JSON, timers, haptics]

    ui --> application
    ui --> domain
    application --> domain
    data -- implements ports --> domain
    main -. builds and injects .-> ui
    main -. builds and injects .-> application
    main -. builds and injects .-> data
```

### Target classes

Based on the approved tech plans for #4, #5 and #6, plus #18, #20 and #21. Names in the issues the architect hasn't planned yet (#21 theme) are placeholders.

```mermaid
classDiagram
    direction LR
    namespace domain {
        class Movie
        class JumpScare
        class JumpScareType
        class MovieReader {
            <<interface>>
            +readAll() Future
        }
        class MovieLoadFailure {
            <<sealed>>
        }
        class PlaybackClock {
            <<interface>>
            +Duration elapsed
            +bool isRunning
            +Stream ticks
            +start()
            +pause()
            +reset()
        }
        class JumpScareAlert {
            <<interface>>
            +warn(JumpScare jumpScare)
        }
        class JumpScareSchedule {
            +dueBetween(Duration after, Duration upTo) List
            +nextAfter(Duration elapsed) JumpScare
        }
    }
    namespace data {
        class HttpMovieReader
        class BundledMovieReader
        class BackendUri
        class MoviePayloadDecoder
        class MovieJsonDecoder
        class JumpScareJsonDecoder
        class TimerPlaybackClock
        class HapticJumpScareAlert
    }
    namespace application {
        class MovieListController {
            +MovieListState state
            +load() Future
        }
        class MovieListState {
            <<sealed>>
        }
        class MovieSelection {
            +Movie value
            +select(Movie movie)
        }
        class PlaybackController {
            +Duration elapsed
            +bool isPlaying
            +JumpScare nextJumpScare
            +start()
            +pause()
            +toggle()
        }
    }
    namespace ui {
        class AppShell
        class AppDestination
        class MovieRoute
        class AppTheme {
            <<placeholder>>
        }
        class MainScreen
        class MoviesScreen
        class MovieScreen
        class AboutScreen
        class MovieLoadErrorView
        class MovieTile
        class JumpScareTile
        class PlaybackComponent
    }

    HttpMovieReader ..|> MovieReader
    BundledMovieReader ..|> MovieReader
    HttpMovieReader --> MoviePayloadDecoder
    BundledMovieReader --> MoviePayloadDecoder
    MoviePayloadDecoder --> MovieJsonDecoder
    MovieJsonDecoder --> JumpScareJsonDecoder
    TimerPlaybackClock ..|> PlaybackClock
    HapticJumpScareAlert ..|> JumpScareAlert
    MovieListController --> MovieReader
    MovieListController --> MovieListState
    PlaybackController --> MovieSelection : as ValueListenable
    PlaybackController --> PlaybackClock
    PlaybackController --> JumpScareAlert
    PlaybackController --> JumpScareSchedule
    Movie *-- JumpScare
    JumpScare --> JumpScareType
    AppShell --> AppDestination
    AppShell --> MainScreen
    AppShell --> AboutScreen
    MainScreen --> MovieListController : watches
    MainScreen --> MoviesScreen
    MainScreen --> MovieLoadErrorView
    MoviesScreen --> MovieTile
    MovieTile --> MovieRoute : opens
    MovieRoute --> MovieSelection : select
    MovieRoute --> MovieScreen
    MovieScreen --> PlaybackController : watches
    MovieScreen --> JumpScareTile
    MovieScreen --> PlaybackComponent
    PlaybackComponent --> PlaybackController : watches
    AppShell --> AppTheme
```

## Toolchain

Flutter is pinned to one exact version in `.github/actions/setup-flutter/action.yml`, which every workflow uses. CI runs `flutter pub get --enforce-lockfile`, and bumps follow "Toolchain" in `docs/TESTING.md` (why: #13).

CI fails when line coverage of all of `lib/` falls below the ratcheting gate in `tool/coverage/coverage_config.dart`. Every `lib/` file counts, untested ones as 0%, and only generated code may be excluded (why: #17).

The `pubspec.yaml` SDK lower bounds (Dart `^3.13.0`, Flutter `>=3.47.0`) match the oldest SDK the dependency graph needs, and they rise only in a dedicated PR because the language version drives formatting and lints (why: #11).

UI code and widget tests import `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`. Non-UI layers import at most `package:flutter/foundation.dart` (why: #9).
