# Design

Owner: **designer**. *Draft written from the existing code. The designer turns it into a full design system.*

## Context drives everything

The app is used **in a dark movie theater, mid-movie, often while scared**. That means:
- **Dark theme by default.** Bright screens annoy other viewers and ruin the user's night vision.
- **Glanceable.** The essentials (time to the next scare, play/pause) are readable in under a second.
- **Large touch targets:** at least 48×48 dp, operable by feel.
- **Silent.** Haptics only, never sound.
- **No spoilers.** Scare descriptions stay collapsed until the user asks.

## Tokens

All design values live in code under `lib/ui/theme/`. Widgets must read them from `Theme.of(context)` or the token classes and never hard-code colors, sizes or fonts.

| Token | Current value | Notes |
|---|---|---|
| Color seed | `Colors.greenAccent` | Material 3 `ColorScheme.fromSeed` |
| Timer font | `E1234` (`fonts/`) | Digital-clock look for the playback timer |
| Spacing | `AppSpacing.screenEdge` 20, `AppSpacing.stackGap` 16 | Interim constants in `lib/ui/theme/app_spacing.dart`. Still needs a full scale. |

## Screens

| Screen | Purpose | States to design |
|---|---|---|
| Movies | Search and pick a movie | loading, error/offline, empty search, list |
| Movie | Scare list and Watch | idle, playing, paused, finished |
| About | App info | — |

## Accessibility

- Text contrast of at least 4.5:1, even on the dark theme.
- Every icon button has a semantic label.
- Supports system text scaling up to 200% without clipping.

## Visual verification

Every screen and component state has a **golden test**. A UI change is reviewed by comparing the golden images in the PR.
