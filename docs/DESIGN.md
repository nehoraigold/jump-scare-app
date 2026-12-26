# Design

Owner: **designer**. *Draft written from the existing code. The designer turns it into a full design system.*

## Context drives everything

The app is used **in a dark movie theater, mid-movie, often while scared**. That means:
- **Dark theme by default.** Bright screens annoy other viewers and ruin the user's night vision.
- **Glanceable.** The essentials (time to the next scare, play/pause) are readable in under a second.
- **Large touch targets:** at least 48×48 dp, operable by feel.
- **Silent.** Haptics only, never sound: no tap or long-press anywhere plays a system sound.
- **No spoilers.** Scare descriptions stay collapsed until the user asks.
- **The app keeps its current name** and has no logo yet. The inspiration's name and cat mark are the owner's call.

## Tokens

All design values live in code under `lib/ui/theme/`. Widgets must read them from `Theme.of(context)` or the token classes and never hard-code colors, sizes or fonts.

**Look:** dark, cinematic and calm: a premium utility, not a horror game. Near-black background (OLED-friendly), one purple accent for brand and primary actions, and red only for a real warning. Nothing glows, pulses or flashes. Dark only, no light theme. The countdown to the next scare is the main visual while watching. The direction comes from `docs/design/inspiration/DESIGN_DIRECTION.md`, adopted where this file says so and never copied.

The token classes hold the target below. The screens move onto it in the issues listed in #99, so the spacing roles keep their current values until then:

| Token class | Current values |
|---|---|
| `AppSpacing` | scale `xs` 4, `sm` 8, `md` 16, `lg` 24, `xl` 32; roles `screenEdge` 20, `stackGap` 16 (= `md`) |
| `AppRadius` | `card` 16, `button` 12 |
| `AppSizes` | `statusIcon` 48, `primaryActionHeight` 56 (the minimum height of `PrimaryActionButton`, which grows with large text), `searchFieldHeight` 56 (the minimum height of the Movies search field), `playbackControl` 72 and `playbackControlIcon` 40 (the round `PlaybackControl` and its icon), `progressBar` 6 (the height of the timer's progress bar, fully rounded), `statusCardIcon` 32 (the icon in `HapticStatusCard`), `adjustTimeButtonMinWidth` 64 (below this width, scaled with the text, the adjust-time buttons wrap to two rows of two) |
| `AppColors` | the palette in the table below. Only `AppColorScheme` reads it |
| `AppColorScheme` | `dark`, built role by role from `AppColors` and never seeded: `primary`/`onPrimary` = `accent`/`onAccent`; `secondary`/`onSecondary` = `surfaceHigh`/`textPrimary`; `error`/`onError` = `error`/`background`; `surface` and `surfaceContainerLowest` = `background`; `surfaceContainerLow`, `surfaceContainer` and `surfaceContainerHigh` = `surface`; `surfaceContainerHighest` = `surfaceHigh`; `onSurface`/`onSurfaceVariant` = `textPrimary`/`textMuted`; `outline` and `outlineVariant` = `outline`; `surfaceTint` and `shadow` transparent |
| `AppTypography` | `textTheme`: `displaySmall` 28/w700 spacing 1.5, `headlineSmall` 24/w700, `titleLarge` 18/w600, `bodyLarge` 16/w400, `labelLarge` 13/w500 spacing 1.2 (sizes and weights only); `countdown` 72/w600 with tabular figures in the system font (the hero picks its color); `muted` = `bodyLarge` in `onSurfaceVariant`; `label` = `labelLarge` in `onSurfaceVariant` (upper-cased by the widget) |
| `AppMotion` | `fade` 150 ms, the only animation; widgets use `Duration.zero` when the platform asks for reduced motion |

`accent` works as a text color, a component border and a fill: it reaches 4.5:1 on `background`, `surface` and `surfaceHigh`. Text on an accent fill is `onAccent` (near-black), never white (white on `accent` is under 3:1). Text pairs reach 4.5:1, checked by `test/ui/theme/theme_contrast_test.dart`.

| Token | Value | Use |
|---|---|---|
| `background` | `#08090D` | screen |
| `surface` | `#171923` | cards, panels, bottom bar |
| `surfaceHigh` | `#20212B` | search field, secondary controls, pressed |
| `outline` | `#2D2F3D` | card borders, dividers |
| `accent` | `#A78BFA` | primary buttons, selected state, icons, progress |
| `onAccent` | `#08090D` | text and icons on `accent` |
| `textPrimary` | `#FFFFFF` | body |
| `textMuted` | `#A1A1AA` | meta text |
| `error` | `#F87171` | the warning color: an imminent scare, major scare icon, errors |

Severity and state are never color alone: they always come with a label or an icon. `caution` (`#FBBF24`) and `success` (`#4ADE80`) from the inspiration are not adopted until a feature needs them.

- **Type (1x):** `display` 28/w700, `headline` 24/w700, `title` 18/w600, `body` 16/w400, `label` 13/w500 uppercase, `countdown` 72/w600 with tabular figures. The system font everywhere; the app bundles no fonts.
- **Spacing:** `xs` 4, `sm` 8, `md` 16, `lg` 24, `xl` 32. **Radius:** `card` 16, `button` 12. **Elevation:** none; use surface steps and `outline` borders, not shadows.
- **Motion:** 150 ms fades only, honoring reduce-motion; no pulsing countdown. **Haptics:** at each scare, plus a light tap on play/pause and the adjust-time buttons (no sound anywhere; Start has no haptic).
- **Icons:** bundled Material rounded/outlined icons only, one per jump scare type, `warning_amber` as the fallback.

## Screens

| Screen | Purpose | States to design |
|---|---|---|
| Movies | Search and pick a movie | loading, error/offline, empty search, list |
| Movie | Scare summary, scare list and Watch | idle, playing, paused, finished |
| Ready | Start the timer when the movie itself begins, and test vibration first | not tested, vibration sent, not felt, unavailable |
| About | App info | — |

**Layouts (target):** every screen has `screenEdge` on each side and `stackGap` between blocks, with `AppHeader` or a back row on top.
- **Movies:** `AppHeader` (the app name), a search field (`surfaceHigh`, `card` radius, 56 high), a `label` section heading, then one `MovieCard` per movie: `surface` with an `outline` border and `card` radius, title in `title`, year and scare count in `textMuted`, a chevron. The whole card is the tap target. No posters until #73.
- **Movie:** back row with the title (`headline`), a `ScareSummary` row of three equal stat tiles (total, major, minor, derived from the scares), the `PrimaryActionButton` "Watch Movie" with a one-line hint under it, then the scare list. A scare tile shows an icon, the timestamp (`title`), the type and a chevron; the description stays collapsed until tapped.
- **Ready** (opened by Watch Movie, before the timer): back button, the movie title (`headline`, wraps), the instruction in `body` ("Press Start when the movie itself begins, after the trailers and ads."), a `HapticStatusCard`, a full-width `SecondaryActionButton` "Test vibration", and the `PrimaryActionButton` "Start" pinned at the bottom while the rest scrolls. Start is always enabled, even when vibration is unavailable. No scares, times or descriptions (no spoilers).
  - `HapticStatusCard`: `surfaceContainer` fill, `card` radius, `md` padding, a 32 dp icon and `body` text. Every state has an icon and words; warnings (unavailable, not felt) use `error` for both. After a test it asks "I felt it" / "I didn't", because Flutter can't detect vibration turned off in settings. It's a live region, and the state swap is a 150 ms fade (instant with reduce-motion).
  - `SecondaryActionButton`: the outlined twin of `PrimaryActionButton`, with the same minimum height and radius, an `outline` border and a `textPrimary` label (never `accent` text on `background`). Test vibration is disabled for 1 s after a tap.
- **Timer (playing, paused, finished):** the hero is the time to the next scare, with a `label` above it ("Next warning in", "Paused", "The movie is over"), a progress bar through the movie, elapsed time, and the round `PlaybackControl` at the bottom, within thumb reach. `AdjustTimeRow`, an `lg` gap and the control form a fixed bottom block that never scrolls, at any text size. Only the content above it (title, hero, progress) scrolls, and only on a screen too small for it, with at least `md` above the bottom block. On the timer the title keeps at most 2 lines, ellipsized, and from 1.5x text 1 line, with no gap above the hero, so the whole top block fits a 360×640 phone at 2x text. Right above the control, `AdjustTimeRow` holds four `AdjustTimeButton`s (-30 s, -15 s, +15 s, +30 s): `surfaceHigh` fill, `title` label, `primaryActionHeight` high, `button` radius, `sm` gaps, wrapping to two rows of two at large text. Minus buttons are disabled at 0:00 and plus buttons at the last scare (fill `surface`, muted label). They make no sound and give one light haptic per tap (none when disabled), screen readers hear "Back 30 seconds" and so on, and each tap announces "Moved to h:mm:ss". When a scare is under 10 seconds away the countdown turns `error` and the label reads "Jump scare now"; after the last scare the label reads "No more warnings" and the number goes away. The countdown reads `mm:ss` under an hour and `h:mm:ss` above, and scales down rather than clip. The bar runs from 0:00:00 to the movie's runtime when the movie data has one, so it reaches 100% exactly when the finished state starts. A movie with no runtime keeps the bar running to the last jump scare. In both cases the value is clamped to 0-100%. The bar has no scare markers and no total-time label, so it never shows where a scare falls. The scare list is hidden while the timer runs. Screen readers hear the countdown in words ("42 seconds to the next warning"), and only label changes are announced. Finished starts when elapsed time reaches the movie's runtime; a movie with no runtime in its data has no finished state. Finished shows a check icon in `accent` under the label instead of the number, and replaces the whole bottom block (the adjust row and the control) with a "Back to movies" `PrimaryActionButton`, pinned in the same place.
- **Loading, error, empty:** centered, one line of `title`, one line of `textMuted`, and for errors a "Try again" `PrimaryActionButton`. The error icon uses `error` and is never the only signal.

**About layout:** `headline` heading, `body` text, `screenEdge` sides, `xl` top and bottom, `stackGap` between them, safe-area aware.

## Accessibility

- Text contrast of at least 4.5:1, even on the dark theme.
- Every icon button has a semantic label.
- Supports system text scaling up to 200% without clipping.

## Visual verification

Every screen and component state has a **golden test**. A UI change is reviewed by comparing the golden images in the PR.
