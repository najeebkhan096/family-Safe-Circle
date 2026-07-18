# 02 · Component Library

All components exist in light + dark, all states (default/pressed/disabled/focus), LTR + RTL.
Pressed state universal rule: scale 0.97 + brightness −4 % over 110 ms (`ease-out-quad`);
focus ring: 2 dp `primary` at 2 dp offset.

## Buttons

| Variant | Spec |
|---|---|
| **Primary** | 56 h, `r-md`, Aurora gradient + `E-glow`, label `label-lg` `onPrimary`. Disabled: gradient → `border` fill, `textTertiary` label, no glow. Loading: label fades out, 20 px spinner in, width preserved. |
| **Secondary** | 56 h, `r-md`, `primaryContainer` fill, `onPrimaryContainer` label. |
| **Outline** | 52 h, 1.5 dp `border` stroke, `textPrimary` label; hover/press tints `primaryContainer @ 40%`. |
| **Ghost/Text** | 44 h, no fill, `primary` label. |
| **Destructive** | Primary geometry, solid `error` fill (no gradient). |
| **SOS button** | 88 px circle, coral radial gradient `#FF6B6B → #E5484D`, white shield icon 36, triple pulsing ring (see motion). Long-press-to-arm. |
| **Icon button** | 44×44 target, 24 icon; "tonal" variant on 40 px `surfaceGlass` circle for map controls. |

## Cards

- **Base card:** `card` surface, `r-lg`, `E1`, padding `sp-16`. Tap ripples with
  `primary @ 6%`.
- **Glass card:** `surfaceGlass` + blur 24 + `borderGlass` 1 px inner top edge. Used over
  the map only.
- **Feature card (dashboard):** padding `sp-20`, optional 44 px leading icon tile
  (`r-sm`, `*Container` bg), `title-md` + `body-sm` secondary.
- **Member card (horizontal, map sheet):** 156×120, glass. Halo-Ring avatar 48 top-left,
  name `title-sm` 1-line, status chip, battery pill bottom-right. Selected: 1.5 dp
  `primary` stroke + lift to `E2`.
- **Member tile (list):** 76 h, avatar 52, name `title-md`, status line `body-sm`
  `textSecondary` ("Home · 5 min ago"), trailing battery pill + distance `numeric-md`.
- **Trip card:** 96 h; leading 56×56 mini route thumbnail (`r-sm`, polyline `primary` on
  `mapTint`); title "Home → School" `title-md`; meta row `body-sm`; trailing driving-score
  ring 36 px.
- **Notification card:** 72 h min; leading 40 px semantic icon tile; unread = 6 px
  `primary` dot + `surface` tinted `primaryContainer @ 25%`; swipe actions (see motion).
- **Timeline card:** leading 24 px node (icon in `*Container` circle) on a 2 dp
  `border` vertical rail; time `label-sm` above title.
- **Stat tile:** value `numeric-lg`, label `body-sm` `textSecondary`, optional 32 px
  sparkline, delta chip (▲ `success` / ▼ `error`).
- **Profile card:** 96 px Halo avatar, name `headline`, phone `body-md`, chips row.

## Avatars & Halo Ring

Sizes 24/32/40/48/64/96. Ring = 2.5 dp gradient stroke at 2 dp gap:
online = Aurora (slow 6 s rotation), driving = amber sweep, SOS = coral pulse,
paused/invisible = dashed `textTertiary`, offline = solid `border`. Fallback = initials
`label-md` on deterministic per-member pastel (8-color set derived from brand hues).
Group stack: overlapping −8 px, max 4 + "+3" pill.

## Inputs

- **Text field:** 56 h, `r-sm`, `surface` fill, 1.5 dp `border` stroke → `primary` on
  focus (animated 160 ms), floating label `body-sm`, leading icon 20 `textTertiary`.
  Error: `error` stroke + 12.5 px helper + gentle 3-cycle shake (see motion).
- **Search bar:** 48 h pill (`r-full`), `surfaceGlass` on map / `surface` elsewhere,
  leading search icon, trailing mic or clear. Expands from icon via container transform.
- **OTP boxes:** 6 × 48×56, `r-sm`; active box `primary` stroke + caret; auto-advance;
  success = all borders flash `success`.
- **Radius slider (geofence):** track 6 dp `border`, active Aurora fill, 28 px thumb
  (white, E2) with floating value bubble "250 m".
- **Segmented control:** 40 h pill container `bg`, animated `surface` E1 thumb slides
  between segments, 220 ms `ease-out-back`.
- **Chips:** 32 h, `r-full`, `label-md`; filter chip selected = `primaryContainer` +
  check; status chips use semantic containers (e.g. "At school" on `secondaryContainer`).
- **Date/time pickers:** M3 pickers reskinned — `r-xl` dialog, Jakarta headers, selected
  day = Aurora circle; range selection tints `primaryContainer @ 40%`.

## Navigation

- **Bottom nav:** 72 h + safe-area, `surfaceGlass` blur 32, top hairline `borderGlass`.
  5 slots: Home · Map · **SOS (center, 56 px raised circle, coral outline idle)** ·
  Chat · Settings. Active: filled icon + label, animated 4 px Aurora pill underneath
  (slides between items, 260 ms `ease-out-quint`). Badge: 16 px `error` counter dot.
- **App bars:** Large title style — `headline` collapses to `title-lg` centered on scroll
  (160 dp → 56 dp), background transitions transparent → `surfaceGlass` blur. Actions =
  icon buttons; avatar trailing on Home.
- **Navigation rail (tablet):** 80 w, same items vertical, labels `label-sm`.
- **Tabs:** text tabs `title-sm`, active `primary` + 3 dp rounded indicator (animated).

## Overlays

- **Bottom sheet:** `r-xl` top, glass, grabber 40×4 `textTertiary @ 40%` at `sp-8`,
  snap points per screen; drag has slight resistance past max.
- **Dialog:** 320 w max (phones), `r-xl`, `surfaceRaised` E3, icon tile 48 top,
  `title-lg`, `body-md` `textSecondary`, stacked full-width buttons (primary bottom).
  Destructive dialogs: coral icon tile + destructive button.
- **Snackbar:** floating 12 dp above nav, `r-md`, inverse surface (`#171A2E` /
  `#F2F3F8`), leading semantic icon, optional action `primary` (light-on-dark variant),
  slides+fades up, auto-dismiss 4 s, swipe-to-dismiss.
- **Toast (map events):** slim glass pill top-center "Maya arrived at School 🏫",
  slides down, 3 s.
- **Menu:** `r-md`, E3, 48 h items, icons leading.

## Data display

- **Badges:** count (16 px circle `error`, `label-sm` white), status dot (10 px with 2 px
  surface casing), "LIVE" badge (`label-sm` white on `error`, pulsing dot), "PREMIUM"
  (sunset-gradient pill + crown 12).
- **Charts** (fl_chart): bars `r-xs` tops, gradient `primary → primary @ 40%`; line charts
  3 dp Aurora stroke + 20 % fill fade; grid = dashed `border`; labels `body-sm`; tap →
  glass tooltip + haptic tick; series-2 `tertiary`, comparisons `textTertiary`.
  Driving-score ring: 8 dp track `border`, animated gradient arc (coral < 60, amber
  60–79, aurora ≥ 80), score `numeric-lg` centered.
- **Dividers:** 1 px `border`, inset `sp-20`; section dividers = `sp-24` gap, no line.
- **Settings row:** 56 h, leading 36 px icon tile (`r-xs`, `*Container`), `body-lg`
  title, trailing chevron / switch / value `body-md` `textSecondary`. Switch: M3, active
  Aurora track.
- **List tile generic:** 64 h, same anatomy without icon tile.

## Loading & skeleton

- **Spinner:** 3 dp Aurora arc, 20/32/48 px.
- **Skeleton:** shapes mirror real component geometry exactly (same radii/sizes);
  base `border @ 60%`, shimmer = 1.4 s translating highlight (white @ 45 % light,
  white @ 6 % dark), diagonal 20°. Max 6 skeleton items per list.
- **Map loading:** `mapTint`-colored placeholder with soft animated grid + centered
  spinner; pins pop in with stagger when ready.
- **Progress bar:** 6 dp, `r-full`, track `border`, Aurora fill; indeterminate =
  sliding 30 % segment.
- **Pull-to-refresh:** custom — Halo ring draws itself (stroke sweep) as you pull,
  rotates while refreshing, ticks ✓ then retracts.
