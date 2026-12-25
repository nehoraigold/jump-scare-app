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

**Look:** a dark, quiet horror mood. Blood red is the one signal color, used sparingly. Nothing glows, pulses or flashes. Dark only, no light theme. The countdown to the next scare is the main visual while watching. Inspiration, never copied: Shudder (mood), Letterboxd (browsing), Flighty (countdown as hero).

The token classes hold the target below. The screens move onto it in #51 to #55, so the spacing roles keep their current values until then:

| Token class | Current values |
|---|---|
| `AppSpacing` | scale `xs` 4, `sm` 8, `md` 16, `lg` 24, `xl` 32; roles `screenEdge` 20, `stackGap` 16 (= `md`) |
| `AppRadius` | `card` 12, `button` 12 |
| `AppSizes` | `statusIcon` 48, `timerPanelMaxWidth` 300 (the timer panel narrows below it when the screen is narrower, and the countdown shrinks to fit), `primaryActionHeight` 56 (the minimum height of `PrimaryActionButton`, which grows with large text), `playbackControl` 72 and `playbackControlIcon` 40 (the round `PlaybackControl` and its icon) |
| `AppColors` | the palette in the table below. Only `AppColorScheme` reads it |
| `AppColorScheme` | `dark`, built role by role from `AppColors` and never seeded: `primary`/`onPrimary` = `signal`/`onSignal`; `secondary`/`onSecondary` = `surfaceHigh`/`textPrimary`; `error`/`onError` = `error`/`background`; `surface` and `surfaceContainerLowest` = `background`; `surfaceContainerLow`, `surfaceContainer` and `surfaceContainerHigh` = `surface`; `surfaceContainerHighest` = `surfaceHigh`; `onSurface`/`onSurfaceVariant` = `textPrimary`/`textMuted`; `outline` and `outlineVariant` = `outline`; `surfaceTint` and `shadow` transparent |
| `AppTypography` | `textTheme`: `displaySmall` 28/w700 spacing 1.5, `headlineSmall` 24/w700, `titleLarge` 18/w600, `bodyLarge` 16/w400, `labelLarge` 13/w500 spacing 1.2 (sizes and weights only); `countdown` 96 in `E1234`; `countdownFontFamily` `E1234`; `timer` = `displaySmall` in `E1234` on `onPrimary` |

`signal` is never a text color on `background` (2.96:1, just under 3:1). Text pairs reach 4.5:1, checked by `test/ui/theme/theme_contrast_test.dart`.

| Token | Value | Use |
|---|---|---|
| `background` | `#0B0B0D` | screen |
| `surface` | `#16161A` | cards, search |
| `surfaceHigh` | `#1F1F25` | expanded rows, pressed |
| `outline` | `#2E2E36` | dividers |
| `signal` | `#B3202A` | primary buttons, imminent countdown |
| `onSignal` | `#F5F1EC` | text on signal |
| `textPrimary` | `#E8E4DE` | body |
| `textMuted` | `#A09A92` | meta text |
| `error` | `#E5736F` | error text and icon |

- **Type (1x):** `display` 28/w700, `headline` 24/w700, `title` 18/w600, `body` 16/w400, `label` 13/w500 uppercase, `countdown` 96. The `E1234` font (`fonts/`) is used for the countdown and timestamps. Headings may use a bundled OFL display font once the owner approves it.
- **Spacing:** `xs` 4, `sm` 8, `md` 16, `lg` 24, `xl` 32. **Radius:** `card` 12, `button` 12. **Elevation:** none; use surface steps, not shadows.
- **Motion:** 150 ms fades only, honoring reduce-motion. **Haptics:** at each scare, plus a light tap on Start and play/pause.
- **Icons:** bundled Material rounded/outlined icons only, one per jump scare type, `warning_amber` as the fallback.

## Screens

| Screen | Purpose | States to design |
|---|---|---|
| Movies | Search and pick a movie | loading, error/offline, empty search, list |
| Movie | Scare list and Watch | idle, playing, paused, finished |
| About | App info | — |

**About layout:** `headline` heading, `body` text, `screenEdge` sides, `xl` top and bottom, `stackGap` between them, safe-area aware.

## Accessibility

- Text contrast of at least 4.5:1, even on the dark theme.
- Every icon button has a semantic label.
- Supports system text scaling up to 200% without clipping.

## Visual verification

Every screen and component state has a **golden test**. A UI change is reviewed by comparing the golden images in the PR.
