# 01 · Foundations

## 1. Color

Halo uses a *deep-space neutral* ramp (blue-black, never pure gray) plus the Aurora brand
pair. All pairs below are validated ≥ 4.5:1 for body text, ≥ 3:1 for large text/icons.

### 1.1 Brand & semantic

| Token | Light | Dark | Usage |
|---|---|---|---|
| `primary` | `#5A5FF0` | `#8B8FFF` | CTAs, active nav, links, focus rings |
| `onPrimary` | `#FFFFFF` | `#10123D` | Text/icons on primary |
| `primaryContainer` | `#E4E5FF` | `#2E3170` | Selected chips, subtle highlights |
| `onPrimaryContainer` | `#2A2D9E` | `#DCDDFF` | Text on container |
| `secondary` (teal) | `#0FA396` | `#3DD6C6` | Secondary actions, "arrived" states, place icons |
| `secondaryContainer` | `#D3F6F2` | `#0F4A44` | Teal-tinted chips/cards |
| `tertiary` (violet) | `#8B5CF6` | `#B79BFF` | Charts series-2, premium accents |
| `gradient.aurora` | `135°, #5A5FF0 → #22C8E5` | `135°, #6E72FF → #35D8F0` | Hero CTA, halo rings, "all safe" |
| `gradient.sunset` | `135°, #FF8A5C → #FF5C7A` | same | Premium/upgrade surfaces only |
| `success` | `#1DA860` | `#4ADE80` | Safe-at-place, battery ok, arrival |
| `warning` | `#E8930C` | `#FBBF24` | Low battery, speeding, geofence exit |
| `error` / SOS coral | `#E5484D` | `#FF6369` | SOS, destructive, offline alerts |
| `info` | `#0E8FD6` | `#38BDF8` | Tips, neutral notifications |
| Each semantic has `*Container` | e.g. success `#DDF5E6` | e.g. success `#123B26` | Toast/badge backgrounds |

### 1.2 Neutrals & surfaces

| Token | Light | Dark | Usage |
|---|---|---|---|
| `bg` | `#F6F7FB` | `#0B0E1A` | Screen background |
| `bgGradient` | subtle `#F6F7FB → #EEF0FA` vertical | radial `#141A33 @ top-center → #0B0E1A` | Dashboard/settings backgrounds — never flat white |
| `surface` / `card` | `#FFFFFF` | `#161B2E` | Cards, sheets (opaque) |
| `surfaceGlass` | `#FFFFFF @ 78%` + blur 24 | `#161B2E @ 72%` + blur 24 | Sheets/cards over map |
| `surfaceRaised` | `#FFFFFF` | `#1D2340` | Dialogs, menus (E3) |
| `textPrimary` | `#171A2E` | `#F2F3F8` | Headings, values |
| `textSecondary` | `#5A5F73` | `#9BA0B5` | Supporting copy, timestamps |
| `textTertiary` | `#9296A8` | `#63687E` | Placeholders, disabled |
| `border` | `#E7E9F2` | `#262D47` | Hairlines, input strokes |
| `borderGlass` | `#FFFFFF @ 60%` (1 px inner) | `#FFFFFF @ 8%` | Glass card edge highlight |
| `scrim` | `#171A2E @ 40%` | `#000000 @ 55%` | Behind dialogs/sheets |
| `mapTint` | custom desaturated style, roads `#DDE1EE` | custom night style, roads `#2A3152`, water `#101630` | Both themes ship branded map styles — default Google/Apple styles are forbidden |

**Icon colors:** default `textSecondary`; active `primary`; on-gradient `#FFFFFF`;
semantic icons use their semantic color at 100 %, container backgrounds at the `*Container` token.

## 2. Typography

Two families: **Plus Jakarta Sans** (display + headings — geometric warmth) and
**Inter** (body/UI — max legibility). Tabular numerals (`fontFeatures: tnum`) for all
speeds, distances, battery %, timers.

| Token | Font / weight | Size / line-height | Tracking | Usage |
|---|---|---|---|---|
| `display-lg` | Jakarta 800 | 40 / 46 | −1.0 | Onboarding heads, "All safe" hero |
| `display-sm` | Jakarta 700 | 32 / 38 | −0.5 | Screen heroes, big stats |
| `headline` | Jakarta 700 | 24 / 30 | −0.25 | Screen titles (large app bar) |
| `title-lg` | Jakarta 600 | 20 / 26 | 0 | Card titles, dialog titles |
| `title-md` | Jakarta 600 | 17 / 22 | 0 | List-tile titles, member names |
| `title-sm` | Inter 600 | 15 / 20 | 0 | Section labels, tab labels |
| `body-lg` | Inter 400 | 16 / 24 | 0 | Paragraphs, chat |
| `body-md` | Inter 400 | 14 / 20 | 0 | Default UI text |
| `body-sm` | Inter 400 | 12.5 / 17 | 0 | Timestamps, captions |
| `label-lg` | Inter 600 | 16 / 20 | +0.1 | Button labels |
| `label-md` | Inter 600 | 13 / 16 | +0.2 | Chips, badges, nav labels |
| `label-sm` | Inter 600 | 11 / 14 | +0.4, uppercase | Overlines ("LIVE", section eyebrows) |
| `numeric-lg` | Jakarta 700 tnum | 28 / 32 | 0 | Speed, driving score |
| `numeric-md` | Inter 600 tnum | 15 / 20 | 0 | Battery %, distances |

All sizes scale with system font settings up to 1.3× without truncation (see
[11-accessibility.md](11-accessibility.md)); layouts must reflow, not clip.

## 3. Spacing, grid, radius, elevation

**Spacing (4-pt base):** `sp-4, sp-8, sp-12, sp-16, sp-20, sp-24, sp-32, sp-40, sp-48, sp-64`.
Rules: screen H-padding `sp-20`; between sections `sp-24`; card internal padding `sp-16`
(dense) or `sp-20` (feature cards); icon-to-label `sp-12`; stacked text `sp-4`.

**Grid:** phones = 4-column fluid, gutter `sp-16`; tablets ≥ 600 dp = 8-column, gutter
`sp-20`, content max-width 720 dp centered for list screens; ≥ 905 dp = 12-column with
two-pane layouts (list + detail).

**Radius (continuous/squircle):** `r-xs` 8 (chips, badges) · `r-sm` 12 (inputs, small
tiles) · `r-md` 16 (buttons, list cards) · `r-lg` 20 (feature cards) · `r-xl` 28 (sheets,
dialogs) · `r-full` (pills, FAB, avatars).

**Elevation (soft, colored, never harsh gray):**

| Level | Light shadow | Dark treatment |
|---|---|---|
| `E0` | none, hairline `border` | hairline `border` |
| `E1` cards | `0 2 8 rgba(23,26,46,.06)` + `0 8 24 rgba(23,26,46,.06)` | surface color step-up + `borderGlass` top edge |
| `E2` sticky/nav/FAB | `0 4 12 rgba(23,26,46,.08)` + `0 12 32 rgba(90,95,240,.10)` | step-up + faint `primary @ 12%` outer glow |
| `E3` dialogs/menus | `0 8 20 rgba(23,26,46,.10)` + `0 24 64 rgba(23,26,46,.14)` | `surfaceRaised` + glow |
| `E-glow` | Aurora `@ 28%` blur 24 under gradient elements | same @ 36 % |

Dark theme expresses depth primarily through **surface lightness steps + edge highlights**,
not shadows.

## 4. Iconography & illustration

- **Icons:** rounded, 2 dp stroke, outlined by default, filled variant for active states.
  Base set: Material Symbols Rounded (weight 500, optical 24). Sizes: 16 (inline), 20
  (list/chips), 24 (default), 28 (nav). Custom icon needs: halo-ring, geofence, SOS shield,
  driving score gauge — drawn on the same 24-grid, 2 dp stroke.
- **Map pins:** never default markers. Pin = 44 px Halo-Ring avatar in a squircle teardrop
  with 4 px white (light) / `#1D2340` (dark) casing + E2 shadow. Place pins = 36 px circle
  with category icon on `secondaryContainer`.
- **Illustration style:** "soft dimensional" — 3D-ish characters with rounded limbs, matte
  gradients from the brand palette, floating on subtle blob shadows; background always
  transparent so illustrations sit on `bgGradient`. Consistent 3:2 canvas, max 260 px tall
  on phones. Used in onboarding, empty states, errors. No flat corporate-Memphis style.

## 5. Responsive & platform rules

- **Small phones (< 360 dp):** `display-*` steps down one token; dashboard cards go
  single-column; map bottom cards shrink to 64 px collapsed height.
- **Large phones:** default spec.
- **Tablets portrait (≥ 600 dp):** navigation rail replaces bottom bar; dashboard becomes
  2-column masonry; sheets become anchored 400 dp side panels on the map.
- **Tablets landscape / ≥ 905 dp:** permanent two-pane — left pane 360 dp (lists/dash),
  right pane map/detail. Chat = list + conversation split.
- **Landscape phones:** map screens hide the dashboard preview and use edge-docked
  controls; other screens keep portrait layout with scroll.
- **Platform:** iOS uses back-swipe + `CupertinoPageTransition`-style shared axis; Android
  uses predictive back. Haptics: light impact on selection, medium on confirm, heavy +
  pattern on SOS. Both platforms use identical visual design (Material 3 base with Halo
  overrides) — no per-platform component forks.
