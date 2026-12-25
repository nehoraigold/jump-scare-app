# Product and Design Inspiration

**Purpose:** Ideas to inspire product and design decisions  
**Status:** Inspiration only; nothing here is decided or required  
**Platforms:** iOS and Android, mobile-first

> **These are ideas, not requirements.** Nothing in this document or its mockups has to be implemented. The product manager and designer choose what to adopt, adapt or drop. Where the text sounds definite ("must", "required", "selected", "out of scope", "MVP"), read it as a suggestion. Decisions belong in issues (including their tech plans), `docs/PRODUCT.md`, `docs/DESIGN.md` and `docs/ARCHITECTURE.md`, which win wherever they differ from this document. That includes its technical guidance, such as data modeling and background timers.

> **The app's name is undecided.** "ScaredyCat" is the current idea, not a final choice, even where the text (such as section 13) states it as fact. Don't rename the app or build branding around it until the owner decides.

> **Important:** The included visuals are concept mockups generated to communicate layout, hierarchy, mood, and interaction intent. Text, film metadata, scare counts, timestamps, and example content shown in the images are illustrative—not verified movie data or implementation requirements.

---

## 1. Product concept

ScaredyCat is a discreet companion for people watching horror movies in theaters. A user finds a movie, starts a manually synchronized session when the feature presentation begins, and receives a haptic warning shortly before a recorded jump scare.

The product promise is:

**Enjoy the movie. Without the jump scares.**

The app should be informative while the user is preparing, then require as little attention as possible once the movie starts.

### Core user journey

1. Discover or search for a movie.
2. Open its detail page and choose how much scare information to reveal.
3. Start a session using the user's saved preferences.
4. Press Start when the actual movie begins.
5. Receive discreet haptic alerts before upcoming scares.
6. Pause, resume, or correct synchronization if needed.
7. End the session.

## 2. Design direction

### Recommended direction: Quiet Signal + Stealth Mode

Combine a polished movie-discovery experience with a highly restrained playback experience.

- **Before playback:** Clear, browsable, informative screens. Posters, movie metadata, scare information, and settings can be visible.
- **During playback:** A near-black interface, large countdown, restrained status indicators, and simple controls.
- **In the background:** Haptics are the primary notification channel. The screen should not need to remain on for the core experience to be useful.

The app is a utility, not a second-screen entertainment experience. Avoid feeds, social mechanics, excessive animation, and unnecessary interaction during a movie.

### Experience principles

1. **Discreet by default.** Do not emit sounds, flash the screen, or require the user to look at the phone for an alert.
2. **Predictable.** Make it clear whether a session is running, paused, or awaiting a manual start.
3. **User-controlled spoilers.** Support both spoiler-free and full-timeline experiences.
4. **Low interaction cost.** The most common actions should be obvious and easy to reach.
5. **Recoverable synchronization.** Users make timing mistakes; correcting them should not require restarting.
6. **Preferences persist.** User settings are independent of individual movie sessions.
7. **Accessible in darkness.** Use legible type, strong hierarchy, and restrained contrast without relying on color alone.

## 3. Information architecture

Proposed top-level areas:

- **Discover:** Search and browse movies; access recent searches or sessions.
- **Movie details:** Movie identity, available scare-data summary, and spoiler-mode choice.
- **Settings:** Persistent user preferences.
- **Active session:** Playback timer, next-warning countdown, and session controls.
- **Optional full timeline:** Detailed upcoming scare list when the user chooses spoiler mode.

The movie details screen should lead directly into session setup or a concise readiness step. Settings should be reachable from the home screen and should not be presented as a mandatory per-session form.

## 4. Screen-by-screen UX direction

### 4.1 Discover / Search

**Goal:** Get the user to the correct movie quickly.

Recommended elements:
- Prominent movie search field.
- Search results with poster, title, year, and edition where relevant.
- Recent searches or recently used movies.
- Optional session history.
- Settings entry point.

Avoid making recommendations or a social feed central to the MVP. Search accuracy and clear movie-edition identification are more important.

### 4.2 Movie details

**Goal:** Confirm the movie and let the user choose their spoiler experience.

Recommended elements:
- Poster or key artwork.
- Title, year, runtime, and edition/version when known.
- Availability/quality indicator for scare data.
- Optional high-level scare summary.
- Two clear spoiler choices:
  - **Spoiler-free:** Reveal only the next warning as it becomes relevant. Do not expose future timestamps or descriptions.
  - **Full timeline:** Show upcoming scare timestamps and optional descriptions/intensity.

The spoiler selection is a persistent user preference, but the user may change it from the movie details screen. Avoid revealing detailed scare information before the user has chosen full-timeline mode.

### 4.3 Settings

**Goal:** Configure defaults once, not repeatedly before every movie.

Settings should be stored per user and automatically applied to new sessions.

Suggested preferences:
- Spoiler mode: Spoiler-free / Full timeline.
- Warning lead time: e.g. 5, 10, 15, or 30 seconds.
- Haptic alerts: On / Off.
- Haptic intensity: Light / Standard / Strong, subject to platform support.
- Dim screen during playback: On / Off.

The values above are initial design suggestions, not final product decisions. Keep the settings model extensible.

A change to a setting during an active session should take effect immediately where practical. Do not require the user to end and restart the session. If a setting cannot safely or reliably be changed mid-session, communicate that constraint clearly.

### 4.4 Session readiness / setup

**Goal:** Ensure the user understands how to synchronize and that haptics work.

Recommended elements:
- Selected movie confirmation.
- Short instruction: press Start when the actual movie begins; exclude trailers and advertisements.
- Haptic test action.
- Clear Start / I'm ready action.

Do not duplicate all persistent settings here. Show a compact summary only if useful, with a route to Settings for changes.

### 4.5 Active session — primary experience

**Goal:** Deliver warnings without distracting the user.

Recommended elements:
- Movie title.
- Running / paused state.
- Large countdown to next warning.
- Elapsed movie time.
- Optional remaining-scare count (consider whether this reveals spoilers).
- Pause / Resume.
- Adjust time.
- End session.

In spoiler-free mode, do not show future scare descriptions or exact timestamps. The countdown may show the next warning's remaining lead-in only when appropriate to the selected warning behavior.

Screen-off/background use is a core requirement to investigate. The product must not imply that a continuously running foreground timer is required if the intended experience is phone-in-pocket use.

### 4.6 Full timeline (optional mode)

**Goal:** Give spoiler-seeking users a useful overview.

Potential elements:
- Ordered scare events.
- Movie-relative timestamps.
- Optional intensity labels.
- Optional descriptions.
- Progress indicator / current position.

Keep the timeline out of the default spoiler-free experience. Consider whether descriptions should remain hidden during playback unless the user explicitly opts in.

## 5. Persistent preferences vs. session state

This separation is intentional and should be reflected in UX, data modeling, and implementation.

### Persistent user preferences

Examples:
- Spoiler mode.
- Warning lead time.
- Haptics enabled.
- Haptic intensity.
- Dim-screen preference.

These belong to the user's profile/settings and should survive app restarts and separate movie sessions.

### Temporary session state

Examples:
- Selected movie and edition.
- Current elapsed playback position.
- Synchronization offset.
- Running / paused / completed status.
- Current/next scare event.
- Session-specific recovery information.

Session state should not overwrite user preferences. A movie session consumes the user's saved defaults; it is not the owner of those defaults.

### Behavioral rule

Changing a persistent preference while a session is active should update the current session immediately when feasible, and should also remain the user's default next time.

Per-movie preference overrides are explicitly out of scope for the initial iteration.

## 6. Manual synchronization UX

Manual synchronization is the selected initial approach.

Expected controls:
- Start: establish the movie-relative zero point when the feature presentation begins.
- Pause: stop advancing movie-relative time.
- Resume: continue from the paused position.
- Adjust time: correct an early or late start without restarting.
- End: finish the session.

Consider quick adjustment increments such as -15s, +15s, -30s, and +30s. These are suggestions to validate, not fixed requirements.

**Data principle:** Store scare events as offsets from the movie's playback timeline, not wall-clock timestamps. Derive alert scheduling from the current session position and the user's configured lead time.

## 7. Visual identity

### Mood

- Dark, cinematic, calm, and modern.
- More premium utility than horror-game aesthetic.
- Avoid gore, jump-scare imagery, distressed fonts, or visual effects that make the app itself startling.
- Use purple for brand identity and primary actions; reserve red for meaningful warning states.

### Suggested color tokens

| Token | HEX | Intended use |
|---|---|---|
| Background | `#08090D` | Main app background; OLED-friendly |
| Surface | `#171923` | Cards, panels, controls |
| Elevated surface | `#20212B` | Inputs, secondary controls |
| Primary accent | `#A78BFA` | Brand, primary actions, selected states |
| Secondary text | `#A1A1AA` | Supporting labels and metadata |
| Primary text | `#FFFFFF` | Main content |
| Warning | `#F87171` | Actual warning / high-intensity state |
| Caution | `#FBBF24` | Optional medium-intensity indicator |
| Success | `#4ADE80` | Active/ready confirmation |

Use semantic tokens rather than scattering raw color values throughout the UI. Check contrast and color-blind accessibility; never communicate severity through color alone.

### Typography

Suggested system-first typography:
- **iOS:** SF Pro / SF Pro Text.
- **Android:** Roboto.
- **Cross-platform alternative:** Inter, if a consistent bundled typeface is preferred.

Suggested hierarchy:
- Screen title: 28–32 pt, semibold.
- Section heading: 18–20 pt, semibold.
- Body: 14–16 pt, regular.
- Supporting metadata: 12–14 pt.
- Active-session countdown: 48–64 pt, medium/semibold, tabular numerals.

Prefer platform-native system fonts for familiarity and performance. Use tabular numerals for timers to prevent visual width changes as digits update.

### Shape, spacing, and iconography

- 8-point spacing rhythm.
- Cards and controls: approximately 12–16 pt corner radius.
- Large primary actions: generous touch targets, preferably at least 44×44 pt on iOS and 48×48 dp on Android.
- Simple line icons, consistent stroke weight.
- Avoid unnecessary shadows; use surface contrast and subtle borders.
- Respect safe areas and platform navigation conventions.

## 8. Motion, haptics, and accessibility

### Motion

- Keep transitions short and restrained.
- Avoid pulsing countdowns, flashing screens, or attention-grabbing animations during playback.
- Reduced Motion settings should be respected.
- Do not use animation as the only indication of a state change.

### Haptics

- Haptics are the primary alert channel.
- Provide an in-app test action before playback.
- Respect system-level haptic settings and platform restrictions.
- Clearly communicate when haptics are unavailable or disabled.
- Avoid overly complex patterns in the MVP; a simple, consistent warning pattern is easier to learn.

### Accessibility

- Support Dynamic Type / font scaling.
- Maintain sufficient contrast.
- Use labels in addition to color and icons.
- Ensure touch targets are sufficiently large.
- Make VoiceOver and TalkBack status announcements meaningful but not excessively verbose.
- Do not assume the user can distinguish vibration patterns without an accessible alternative.

## 9. Platform guidance

Maintain one shared product design system while adapting implementation details to iOS and Android.

Areas requiring platform-specific evaluation:
- Haptic APIs and user/system settings.
- Background execution and scheduled notifications.
- Lock-screen presentation (e.g. Live Activities on iOS and notifications on Android).
- Battery optimization and notification permissions.
- App lifecycle recovery after suspension or termination.
- Accessibility conventions and navigation.

Do not promise uninterrupted background timers or exact haptic delivery until platform behavior has been validated on real devices. Persist session timestamps/position and design recovery behavior rather than depending only on an in-memory timer.

## 10. MVP recommendation

### Core experience
1. Movie search and selection.
2. Movie details and edition identification.
3. Scare data availability indication.
4. Spoiler-free and full-timeline modes.
5. Persistent user settings.
6. Manual start, pause, resume, adjust-time, and end controls.
7. Configurable lead time and haptic enablement.
8. Haptic test.
9. Background/lock-screen behavior investigation and a reliable session recovery strategy.

### Defer / validate later
- Per-movie settings overrides.
- User accounts and cross-device preference sync, unless required by product strategy.
- Social features and community submissions.
- Recommendations and discovery feeds.
- Advanced scare categories and elaborate haptic patterns.
- Automatic playback detection or audio recognition.
- Extensive session analytics.

## 11. Product questions to resolve

These are decision points for product evaluation, not assumptions baked into the design:

1. What is the authoritative source and quality bar for movie scare timestamps?
2. How will different cuts, editions, runtimes, and theatrical versions be identified?
3. How should the app handle trailers, ads, intermissions, and delayed starts?
4. What should happen if the OS suspends or terminates the app?
5. Can haptic alerts be delivered reliably with the screen locked on both platforms?
6. Should a warning be scheduled at `scare timestamp - lead time`, and what happens if the user adjusts time inside that lead-time window?
7. What is the minimum useful scare metadata for spoiler-free mode?
8. Should session recovery be automatic after app relaunch, or should the user confirm resumption?

## 12. Handoff notes

Use the mockups as visual direction, not pixel-perfect implementation specs. The most important product distinction is the separation between:

- A rich preparation experience.
- A discreet active-session experience.
- Persistent user preferences.
- Temporary movie-session state.

Prioritize validating timing accuracy, haptic delivery, background behavior, and the spoiler-free interaction before investing in secondary discovery or community features.

---

## Included assets

- `scaredycat_design_board.png` — full design direction board.

All imagery is illustrative concept art. Treat any generated text, film details, counts, and timestamps as placeholders.


## 13. Brand update: ScaredyCat

The product name is **ScaredyCat**. Replace the previous ghost mark with a friendly, recognizable cat icon.

### Cat mark direction
- Use a simple cat-head silhouette or line-art face.
- Pointed ears and a compact face should remain recognizable at small app-icon sizes.
- Purple is the primary brand treatment; a dark/black face fill can be used against the purple outline.
- Keep the expression friendly and slightly mischievous, not frightening or childish.
- Avoid adding a ghost, sheet, or floating-spirit motif.
- Use the cat mark consistently in the app icon, home header, and brand assets.

### Wordmark
- Spell the brand exactly: **ScaredyCat**.
- Suggested treatment: “Scaredy” in the primary text color and “Cat” in the purple accent.
- Do not use “NoJump” in product UI, assets, or copy.

The presentation board uses the ScaredyCat name and cat icon. The generated visuals are still illustrative and should be treated as design references rather than final production assets.
