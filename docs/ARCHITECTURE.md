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

### Classes today (`main` at `eacd8c1`)

This is what the code looks like before the roadmap below. Dashed arrows are the violations: global or concrete dependencies that can't be replaced in tests.

```mermaid
classDiagram
    direction LR
    class MyApp
    class MyHomePage {
        -int selectedIndex
    }
    class MainScreen {
        -Future allMovies
    }
    class MoviesScreen {
        -List movies
        -filterMovies(String search)
    }
    class MovieScreen
    class AboutScreen
    class MovieTile
    class JumpScareTile
    class PlaybackComponent
    class AppState {
        +Movie selectedMovie
        +Duration currTime
        +Metronome metronome
        +setMovie(Movie movie)
        +startMovie()
        +pauseMovie()
        +toggle()
        +nextJumpScare() JumpScare
    }
    class HttpClient {
        +String host
        +getMovies() Future
    }
    class Movie {
        +String title
        +String director
        +String year
        +fromJson(Map json)$ Movie
    }
    class JumpScare {
        +Duration time
        +String description
        +fromJson(Map json)$ JumpScare
    }
    class JumpScareType {
        <<enumeration>>
        unknown
        major
        minor
    }
    class Metronome {
        <<concrete>>
    }
    class HapticFeedback {
        <<static>>
    }

    MyApp --> AppState : creates
    MyApp --> MyHomePage
    MyHomePage --> MainScreen : switch on index
    MyHomePage --> AboutScreen
    MainScreen ..> HttpClient : global client
    MainScreen --> MoviesScreen
    MainScreen --> MovieScreen : swapped in place
    MoviesScreen --> MovieTile
    MovieScreen --> JumpScareTile
    MovieScreen --> PlaybackComponent
    MainScreen ..> AppState
    MovieTile ..> AppState
    MovieScreen ..> AppState
    PlaybackComponent ..> AppState
    AppState ..> Metronome : constructs
    AppState ..> HapticFeedback : static call
    HttpClient --> Movie : parses
    Movie *-- JumpScare
    JumpScare --> JumpScareType
```

### Target layers

```mermaid
flowchart TB
    main[main.dart<br/>composition root]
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

### Target classes (after the roadmap)

Based on the approved tech plans for #4, #5 and #6, plus #18, #20 and #21. Names in the issues the architect hasn't planned yet (#20 shell, #21 theme) are placeholders.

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
            +clear()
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
        class AppShell {
            <<placeholder>>
        }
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
    AppShell --> MainScreen
    AppShell --> AboutScreen
    MainScreen --> MovieListController : watches
    MainScreen --> MoviesScreen
    MainScreen --> MovieLoadErrorView
    MoviesScreen --> MovieTile
    MovieTile --> MovieSelection : select
    AppShell --> MovieScreen : pushes route
    MovieScreen --> PlaybackController : watches
    MovieScreen --> JumpScareTile
    MovieScreen --> PlaybackComponent
    PlaybackComponent --> PlaybackController : watches
    AppShell --> AppTheme
```

## Current state: known violations

The code predates these rules. Every item has a `tech-debt` issue. Whoever fixes an item removes it from this list in the same PR.

1. **Unused `google_fonts`** pulls in `path_provider` and its native plugins, and is 3 major versions behind. → #14
2. **Outdated packages:** `flutter_lints` 5 → 6 (major) → #16. The minor and patch updates are done (#15).
3. **`environment.sdk: ^3.1.1`** is lower than the dependency graph needs, and it pins language version 3.1. → #11
4. **Folder layout** doesn't match the layers, and only review enforces the dependency rule and the file-size limit. → #18
5. **Navigation.** `MainScreen` swaps `MovieScreen` in place, so the system Back gesture leaves the app. The tab `switch` throws `UnimplementedError` (breaks open/closed). The root widgets keep the template names `MyApp` and `MyHomePage`. → #20
6. **Magic values.** Colors, sizes, radii, shadows, padding and the `'E1234'` font family string are hard-coded in widgets. `ThemeData` lives in `lib/ui/theme/app_theme.dart` but still has no dark variant. → #21
7. **Lint rules** are the unmodified Flutter template. Strict casts, unhandled futures and immutability aren't checked. → #22
8. **Test coverage is about 10%** (see the baseline below). There is no coverage gate, there are no widget tests for most UI, and there are no golden tests. → #17, #23, #24

Fixed since the list was written: the broken build and the template widget test (#3, PR #8), the unpinned toolchain (#13, PR #28, ADR-002), `_MoviesScreenState` taking data through its constructor (#3), movie loading through a hard-coded global HTTP client (#4, PR #19), `AppState` mixing selection, timing and haptics, which also skipped a jump scare on a late tick and kept the old movie's time (#5, ADR-006), the duplicated duration formatting, dead code, unused `english_words` and stale `MoviesScreen` list copy (#6), and the ten `deprecated_member_use` suppressions on `package:flutter/material.dart` imports (#9, ADR-005).

## Tech-debt roadmap

The owner's goal is a clean codebase with no tech debt. The issues below clear the whole list. They run in this order, and each issue's `Depends on:` line enforces it.

| # | Issue | Priority | Depends on | Clears |
|---|---|---|---|---|
| 1 | #13 Pin the Flutter version in CI and commit a matching lockfile | P1 | none | done |
| 2 | #4 Put movie loading behind an interface (PR #19) | P1 | none | done |
| 3 | #14 Remove the unused `google_fonts` dependency | P2 | none | 1 |
| 4 | #16 Upgrade `flutter_lints` to 6.0.0 | P2 | #13 | 2 (part) |
| 5 | #15 Apply all minor and patch dependency updates | P2 | #13, #14 | 2 (part) |
| 6 | #17 Add a CI coverage gate that counts untested files | P2 | #13 | 8 (part) |
| 7 | #9 Migrate to `material_ui` and remove the suppressions | P2 | #13 | done |
| 8 | #5 Split `AppState` into selection, playback clock and alert | P2 | #4 | done |
| 9 | #6 Remove duplicated duration formatting and dead code (PR #35) | P3 | #4 | done |
| 10 | #11 Raise the pubspec SDK constraint | P3 | #9 | 3 |
| 11 | #22 Enforce the code standards with stricter analyzer rules | P2 | #16, #5, #6, #11 | 7 |
| 12 | #18 Move UI into `lib/ui/` and enforce the layer rule with a test | P2 | #5, #6, #11 | 4 |
| 13 | #20 Make navigation route-based | P2 | #18 | 5 |
| 14 | #21 Move hard-coded design values into theme tokens | P2 | #18 | 6 |
| 15 | #23 Widget tests for the remaining screens and components | P2 | #17, #18, #20 | 8 (part) |
| 16 | #24 Golden tests for every screen and component state | P3 | #21, #23 | 8 (part) |

```mermaid
flowchart LR
    i13["#13 pin CI"] --> i16["#16 flutter_lints 6"]
    i13 --> i15["#15 minor updates"]
    i14["#14 google_fonts"] --> i15
    i13 --> i17["#17 coverage gate"]
    i13 --> i9["#9 material_ui"]
    i9 --> i11["#11 SDK floor"]
    i4["#4 movie loading"] --> i5["#5 split AppState"]
    i4 --> i6["#6 DRY + dead code"]
    i16 --> i22["#22 strict lints"]
    i5 --> i22
    i6 --> i22
    i11 --> i22
    i5 --> i18["#18 lib/ui + arch test"]
    i6 --> i18
    i11 --> i18
    i18 --> i20["#20 navigation"]
    i18 --> i21["#21 theme tokens"]
    i17 --> i23["#23 widget tests"]
    i18 --> i23
    i20 --> i23
    i21 --> i24["#24 goldens"]
    i23 --> i24
```

**Sequencing rules.** #11 reformats every file and #18 moves every UI file. Neither should run alongside another open PR on `lib/`. Each new ADR takes the next free number on `main` when its PR opens: #13 took ADR-002, #4 took ADR-003 and ADR-004, #9 took ADR-005, #5 took ADR-006, and #11 adds one.

### Coverage baseline (`main` at `eacd8c1`)

Measured with `flutter test --coverage`. Files that no test imports count as 0%. Without that correction, `lcov.info` reports 59%.

| File | Lines hit / found |
|---|---|
| `lib/model/movie.dart` | 13 / 28 |
| `lib/utils/utils.dart` | 9 / 9 |
| `lib/app_state.dart` | 0 / 36 |
| `lib/components/jump_scare_tile.dart` | 0 / 16 |
| `lib/components/movie_tile.dart` | 0 / 11 |
| `lib/components/playback_component.dart` | 0 / 27 |
| `lib/home_page.dart` | 0 / 17 |
| `lib/http/client.dart` | 0 / 4 |
| `lib/main.dart` | 0 / 9 |
| `lib/screens/about_screen.dart` | 0 / 8 |
| `lib/screens/main_screen.dart` | 0 / 15 |
| `lib/screens/movie_screen.dart` | 0 / 24 |
| `lib/screens/movies_screen.dart` | 0 / 21 |
| `lib/screens/watch_movie_screen.dart`, `lib/data_provider/movie_data_provider.dart` | no executable lines |
| **Total** | **22 / 225 (about 10%)** |

## Decisions (ADRs)

Record each significant decision as `### ADR-NNN: Title` with **Context / Decision / Consequences**, newest last.

### ADR-001: State management with `provider` + `ChangeNotifier`
**Context:** The app already uses `provider`. **Decision:** Keep it. State holders live in `application/` and receive their dependencies through constructors. **Consequences:** Simple and well known. Revisit if state becomes complex across screens.

### ADR-002: Pin the Flutter toolchain in one composite action
**Context:** CI installed whatever Flutter was current on `stable`. Flutter 3.47 turned `main` red without a code change, and the committed `pubspec.lock` was never the one CI tested. **Decision:** Pin one exact Flutter version in `.github/actions/setup-flutter/action.yml`, which every workflow that needs Flutter uses. CI runs `flutter pub get --enforce-lockfile`. Bumps happen only in a dedicated PR (see `docs/TESTING.md`). Rejected: `environment.flutter` + `flutter-version-file` (couples the pin to pub's loose constraint resolution and collides with `environment` changes), a repository variable (lives outside the repo, so a bump isn't reviewed), and repeating the version in each workflow (not DRY). **Consequences:** Builds are reproducible and toolchain changes get reviewed. Someone has to bump the version deliberately, and local developers should use the same version.

### ADR-003: Backend URL is build-time configuration, HTTPS only
**Context:** The backend host was hard-coded (a temporary ngrok host over plain `http`). **Decision:** The base URL comes from `--dart-define=BACKEND_URL=https://<host>/`. The composition root validates it with `BackendUri.parse`: it must be absolute, use `https`, have a host, and have no query or fragment. A set but invalid value fails fast at startup with a message naming `BACKEND_URL`. A missing or blank value selects the bundled data instead (why: #37). **Consequences:** No host is committed, and each build targets its backend explicitly. Local development against an `http://` backend needs a TLS tunnel. Relaxing HTTPS-only needs a new ADR.

### ADR-004: Ports report failures as sealed exception types
**Context:** Callers must handle every way a port can fail, and the UI must show a distinct message per failure. **Decision:** A port documents one `sealed` exception base (for example `MovieLoadFailure`) and its implementations translate every expected error into a subtype of it. Nothing else may escape, except `Error`s, which are bugs. Dart requires a sealed class's subtypes to live in the same library, so a sealed hierarchy may share one file. This is the only exception to "one public type per file". **Consequences:** `switch` over a failure is checked for exhaustiveness by the compiler, and adding a failure type breaks every switch that must handle it.

### ADR-005: Use `material_ui` instead of `package:flutter/material.dart`
**Context:** Flutter 3.47 deprecated `package:flutter/material.dart`. The Material library now ships as the first-party pub package `material_ui`. Suppressing the deprecation hides other deprecated-API use from the analyzer. **Decision:** Depend on `material_ui` and import `package:material_ui/material_ui.dart` in UI code and widget tests. Non-UI layers import only `package:flutter/foundation.dart` (or nothing from Flutter). Never import both Material libraries, because their types are distinct. `test/tooling/material_ui_migration_test.dart` fails if a `flutter/material.dart` import or a deprecation suppression comes back. **Consequences:** Requires Flutter ≥ 3.47 and Dart ≥ 3.13 (CI pins 3.50.4, see ADR-002). Material updates now arrive through `pubspec` bumps instead of SDK upgrades. Packages that still use `flutter/material` types can't be mixed into our theme.

### ADR-006: Playback timing
**Context:** `AppState` counted seconds by adding one on each tick of a periodic timer, and fired a jump scare only when the count equalled its time. A late or dropped tick drifted the clock and skipped the scare, and none of it could be tested without real time. **Decision:** Elapsed time comes from a monotonic `Stopwatch` behind the `PlaybackClock` port (`TimerPlaybackClock`). Its periodic ticks only trigger re-evaluation and never carry the time. On each tick, `PlaybackController` alerts for the jump scares *crossed* since its last check (`JumpScareSchedule.dueBetween`, `after` exclusive, `upTo` inclusive), with one alert per tick even when several are crossed. `fake_async` and `clock` are dev dependencies, so the real clock is tested deterministically by injecting `clock.stopwatch()` inside `fakeAsync`. **Consequences:** A late tick can't skip a scare and the displayed time can't drift. Scares crossed while the app was suspended collapse into one buzz on resume, which is acceptable until background alerts get their own issue.
