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
  - Design values live only in lib/ui/theme/ as token classes (AppSpacing, AppRadius, AppSizes, AppColors, AppTypography, AppMotion) or ThemeData; test/design_token_rules_test.dart rejects Colors.*, font family strings and numeric spacing, size or radius literals elsewhere in lib/ui/ (why: #21).
  - The ColorScheme is AppColorScheme.dark, built explicitly from AppColors and never seeded, and widgets read colors only through it; test/design_token_rules_test.dart rejects AppColors outside lib/ui/theme/ (why: #50).
  - A jump scare type's label, icon and color come only from JumpScareTypeStyle, and the type is always shown as text or icon as well as color (why: #104).
- **Immutability by default:** `final` fields, `const` constructors, models that never change after creation.
- **Explicit errors.** No silent `catch`, no `print`. Failures are modeled (sealed result types or typed exceptions) and shown to the user.
  - A port reports failures as one `sealed` exception base that its implementations translate every expected error into. The subtypes share the base's file, the only exception to one public type per file (why: #4).
- **Widgets are thin.** A widget renders state and forwards user intent. Logic lives in plain Dart classes that can be unit-tested without Flutter.

### Enforcement

The lint baseline is `flutter_lints` 6 (`lints` 6.x `recommended` plus the Flutter rules), included from `analysis_options.yaml` (why: #16). Fix findings in code; never add `// ignore:` lines or disable a rule without a tech plan.

- `analysis_options.yaml` enables the strict analyzer modes and a rule list grouped by the standard each rule enforces; correctness and future rules are errors, and rules are added or dropped only through a tech plan (why: #22).
- Code under `lib/` is always imported as `package:jump_scare_app/...`, so layer checks match one form (why: #22).
- A `TODO` is written `// TODO(#N): ...` and the architecture test rejects any other form (why: #22).

| Standard | Enforced by |
|---|---|
| Explicit errors, no silent failures | Strict modes (`strict-casts`, `strict-inference`, `strict-raw-types`); `avoid_dynamic_calls`, `avoid_catches_without_on_clauses`, `only_throw_errors`, plus `empty_catches` and `avoid_print` from `flutter_lints`, all as errors |
| No unhandled futures | `unawaited_futures`, `discarded_futures`, `avoid_void_async`, `cancel_subscriptions`, `close_sinks`, all as errors |
| Immutability by default | `prefer_final_fields`, `prefer_final_locals`, `prefer_final_in_for_each`, `prefer_const_constructors`, `prefer_const_constructors_in_immutables`, `prefer_const_declarations`, `prefer_const_literals_to_create_immutables` |
| Clear names, readable code | `always_declare_return_types`, `type_annotate_public_apis`, `avoid_positional_boolean_parameters`, `use_named_constants`, `unnecessary_lambdas` |
| Consistency (one way to do things) | `always_use_package_imports`, `prefer_single_quotes`, `directives_ordering` |
| Layout | `dart format` |
| Layers, `lib/` folders, file size, one-way imports | `test/architecture_test.dart` |
| No `TODO` without an issue number | `test/architecture_test.dart` |
| No hard-coded design values in widgets | `test/design_token_rules_test.dart` |
| **Review only** | SOLID, function size, naming quality, *why*-not-*what* comments, no magic values, thin widgets |

Rules left out on purpose:
- `flutter_style_todos`: it wants `TODO(username): ...`, an owner rather than an issue, so the architecture test checks the format instead.
- `public_member_api_docs`: forces doc comments, against "minimal comments".
- `one_member_abstracts`: flags single-method ports such as `MovieReader`, against interface segregation.
- `prefer_relative_imports`: conflicts with the package-import rule above.
- `always_specify_types`, `require_trailing_commas`, `lines_longer_than_80_chars`: type inference and `dart format` own these, and the rules would fight the formatter.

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

Widgets in lib/ui/components/ take data and callbacks through their constructors and never read providers; only screens watch state holders (why: #51).

Headings shown in upper case use CapsHeading, and other upper-case text uses CapsText, the one place that upper-cases visible text and keeps the written text as the semantics label (why: #115).

Full-screen loading, error and empty states are built with StatusView, and movie-load failure copy lives only in MovieLoadFailureMessage (why: #107).

The composition root injects a factory for each collaborator a state holder owns and disposes, so a remounted provider never receives a disposed instance (why: #18).

Platform side effects (time, haptics, network, storage) always sit behind a domain interface, so tests can substitute fakes.

Taps never play a system sound: `AppTheme` turns off `enableFeedback` for every button, list tile and tooltip, widgets whose default overrides the theme set it off themselves, and Android's `MainActivity` mutes view sound effects; only play/pause and adjust-time confirm a tap, through `TapFeedback`, which is lighter than `JumpScareAlert` (why: #111).

Every jump scare vibration (the alert and the haptic test) goes through the HapticDevice port, which alone knows the pattern and which platforms can't vibrate, so a haptic test feels exactly like a real alert (why: #110).

Jump scare order is known only to JumpScareSchedule; UI lists scares through JumpScareSchedule.inTimeOrder, never in payload order (why: #23).

Elapsed playback time comes from a monotonic clock behind `PlaybackClock`. Ticks only trigger re-evaluation, and `PlaybackController` alerts for every jump scare crossed since its last check (why: #5).

Moving playback goes only through `PlaybackController.adjustBy`, clamped by `PlaybackRange` to 0..`JumpScareSchedule.end`; it sets the alert boundary to the new position, so scares at or before it never alert and scares after it alert once when reached (why: #109).

The time to the next jump scare and whether it is imminent come only from `ScareCountdown`, and timer progress only from `ProgressSpan`, which runs to `MovieEnd.time` when known and otherwise to the last jump scare; widgets never subtract scare times or compare against the threshold (why: #105, #132).

Whether a movie is over comes only from `MovieEnd`: its optional runtime, never earlier than the last jump scare, and a movie with no runtime never finishes on its own (why: #106).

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

Based on the approved tech plans for #4, #5 and #6, plus #18, #20, #21, #51, #104, #105, #106, #107, #109, #110, #111, #115 and #132.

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
            +seekTo(Duration position)
        }
        class PlaybackRange {
            +Duration end
            +canMoveBack(Duration position) bool
            +canMoveForward(Duration position) bool
            +shift(Duration position, Duration offset) Duration
        }
        class JumpScareAlert {
            <<interface>>
            +warn(JumpScare jumpScare)
        }
        class HapticDevice {
            <<interface>>
            +bool isUnavailable
            +vibrate()
        }
        class TapFeedback {
            <<interface>>
            +confirmTap()
        }
        class JumpScareSchedule {
            +Duration end
            +dueBetween(Duration after, Duration upTo) List
            +nextAfter(Duration elapsed) JumpScare
        }
        class ScareCountdown {
            +Duration remaining
            +bool isImminent
        }
        class JumpScareTally {
            +int total
            +int major
            +int minor
            +bool isEmpty
        }
        class MovieEnd {
            +Duration time
            +hasPassed(Duration elapsed) bool
        }
        class ProgressSpan {
            +Duration end
            +at(Duration elapsed) double
        }
    }
    namespace data {
        class HttpMovieReader
        class BundledMovieReader
        class BackendUri
        class MoviePayloadDecoder
        class MovieJsonDecoder
        class JumpScareJsonDecoder
        class ClockTime
        class TimerPlaybackClock
        class HapticJumpScareAlert
        class PlatformHapticDevice
        class HapticTapFeedback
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
            +ScareCountdown countdown
            +double progress
            +PlaybackStatus status
            +bool canMoveBack
            +bool canMoveForward
            +start()
            +pause()
            +toggle()
            +adjustBy(Duration offset)
            +dismissFinished()
        }
        class PlaybackStatus {
            <<enumeration>>
        }
        class HapticCheckController {
            +HapticCheckStatus status
            +bool canTest
            +testVibration()
            +confirmFelt()
            +reportNotFelt()
        }
    }
    namespace ui {
        class AppShell
        class AppDestination
        class MovieRoute
        class AppTheme
        class MainScreen
        class MoviesScreen
        class MovieScreen
        class AboutScreen
        class MovieLoadErrorView
        class MovieListLoadingView
        class StatusView
        class MovieLoadFailureMessage
        class MovieCard
        class MovieSearchField
        class SectionHeading
        class CapsHeading
        class CapsText
        class JumpScareTile
        class JumpScareTypeStyle
        class ScareSummary
        class ScareCountdownHero
        class MovieTitleRow
        class PlaybackProgress
        class PrimaryActionButton
        class PlaybackControl
        class AdjustTimeRow
        class AdjustTimeButton
        class AppHeader
        class ReadyRoute
        class ReadyScreen
        class SecondaryActionButton
        class HapticStatusCard
        class HapticStatusMessage
    }

    HttpMovieReader ..|> MovieReader
    BundledMovieReader ..|> MovieReader
    HttpMovieReader --> MoviePayloadDecoder
    BundledMovieReader --> MoviePayloadDecoder
    MoviePayloadDecoder --> MovieJsonDecoder
    MovieJsonDecoder --> JumpScareJsonDecoder
    MovieJsonDecoder --> ClockTime
    JumpScareJsonDecoder --> ClockTime
    TimerPlaybackClock ..|> PlaybackClock
    HapticJumpScareAlert ..|> JumpScareAlert
    PlatformHapticDevice ..|> HapticDevice
    HapticTapFeedback ..|> TapFeedback
    HapticJumpScareAlert --> HapticDevice
    HapticCheckController --> HapticDevice
    MovieListController --> MovieReader
    MovieListController --> MovieListState
    PlaybackController --> MovieSelection : as ValueListenable
    PlaybackController --> PlaybackClock
    PlaybackController --> JumpScareAlert
    PlaybackController --> JumpScareSchedule
    PlaybackController --> MovieEnd
    PlaybackController --> ProgressSpan
    PlaybackController --> PlaybackStatus
    MovieEnd --> JumpScareSchedule
    ProgressSpan --> MovieEnd
    ProgressSpan --> JumpScareSchedule
    Movie *-- JumpScare
    JumpScare --> JumpScareType
    AppShell --> AppDestination
    AppShell --> MainScreen
    AppShell --> AboutScreen
    MainScreen --> MovieListController : watches
    MainScreen --> MoviesScreen
    MainScreen --> MovieLoadErrorView
    MainScreen --> MovieListLoadingView
    MovieLoadErrorView --> StatusView
    MovieLoadErrorView --> MovieLoadFailureMessage
    MovieListLoadingView --> StatusView
    MoviesScreen --> AppHeader
    MoviesScreen --> MovieSearchField
    MoviesScreen --> SectionHeading
    MoviesScreen --> MovieCard
    MoviesScreen --> StatusView
    MoviesScreen --> MovieRoute : opens
    MovieRoute --> MovieSelection : select
    MovieRoute --> MovieScreen
    MovieScreen --> PlaybackController : watches
    MovieScreen --> JumpScareTile
    MovieScreen --> ScareSummary
    MovieScreen --> SectionHeading
    AppHeader --> CapsHeading
    SectionHeading --> CapsHeading
    CapsHeading --> CapsText
    ScareCountdownHero --> CapsText
    ScareSummary --> JumpScareTally
    ScareSummary --> JumpScareTypeStyle
    JumpScareTile --> JumpScareTypeStyle
    MovieScreen --> ScareCountdownHero
    MovieScreen --> MovieTitleRow
    MovieScreen --> PrimaryActionButton
    ScareCountdownHero --> PlaybackStatus
    MovieRoute --> PlaybackController : dismissFinished
    MovieScreen --> PlaybackProgress
    MovieScreen --> PlaybackControl
    MovieScreen --> AdjustTimeRow
    MovieScreen --> TapFeedback
    AdjustTimeRow --> AdjustTimeButton
    PlaybackController --> PlaybackRange
    ScareCountdownHero --> ScareCountdown
    PlaybackController --> ScareCountdown
    MovieScreen --> ReadyRoute : opens
    ReadyRoute --> HapticCheckController : creates
    ReadyRoute --> ReadyScreen
    ReadyScreen --> HapticCheckController : watches
    ReadyScreen --> PlaybackController : start
    ReadyScreen --> HapticStatusCard
    ReadyScreen --> SecondaryActionButton
    HapticStatusCard --> HapticStatusMessage
    AppShell --> AppTheme
```

## Toolchain

Flutter is pinned to one exact version in `.github/actions/setup-flutter/action.yml`, which every workflow uses. CI runs `flutter pub get --enforce-lockfile`, and bumps follow "Toolchain" in `docs/TESTING.md` (why: #13).

CI fails when line coverage of all of `lib/` falls below the ratcheting gate in `tool/coverage/coverage_config.dart`. Every `lib/` file counts, untested ones as 0%, and only generated code may be excluded (why: #17).

The `pubspec.yaml` SDK lower bounds (Dart `^3.13.0`, Flutter `>=3.47.0`) match the oldest SDK the dependency graph needs, and they rise only in a dedicated PR because the language version drives formatting and lints (why: #11).

UI code and widget tests import `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`. Non-UI layers import at most `package:flutter/foundation.dart` (why: #9).
