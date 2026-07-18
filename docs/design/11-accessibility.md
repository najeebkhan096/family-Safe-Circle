# 11 · Accessibility, RTL & Inclusivity

Accessibility is a release gate, not a layer: every component spec in
[02-components.md](02-components.md) ships with its semantics.

## Text & scaling
- Support system font scale to **1.3× with zero truncation** (layouts reflow: stat
  grids drop to 1-col, chips wrap, app bars grow) and to 2.0× with scrolling
  fallbacks. Test matrix includes 1.0 / 1.3 / 2.0 on small phone width (320 dp).
- Never bake text into images/illustrations.

## Contrast & color
- All text ≥ 4.5:1 (≥ 3:1 for ≥ 18 px bold), verified per token pair in both themes.
- **High-contrast mode:** alternate token set — borders step to `textSecondary`,
  glass surfaces become opaque, gradient text becomes solid `primary`.
- **Color-blind safety:** status never color-only — battery pills include %, halo
  rings pair color with pattern (dashed = paused, pulse = SOS), map speed gradient
  paired with labels, charts use distinct shapes/labels per series. Palette checked
  for deuteranopia/protanopia separability (coral/teal/indigo chosen for this).

## Screen readers (TalkBack / VoiceOver)
- Every interactive element: label + role + state + hint. Composite cards read as
  one sentence ("Maya. At School. Battery 82 percent. Updated 2 minutes ago.
  Double-tap for details.") with inner actions exposed as custom actions.
- Map is never the only path: member rail, lists and buttons mirror all map
  functions. Live updates use polite announcements; SOS uses assertive.
- Charts expose data-table semantics (values list on long-press).
- Focus order follows visual order; sheets trap focus; dismiss actions always
  reachable.

## Touch & motor
- Minimum target 44×44 (48 preferred); destructive actions separated ≥ `sp-16`
  from safe ones; swipe gestures always have button/menu equivalents; long-press
  SOS has switch-access dialog path; no time-critical gestures except SOS cancel
  (which is a giant 64 px button).

## Motion & audio
- `disableAnimations` honored globally (fades ≤ 80 ms, no parallax, static
  illustrations, no pulsing rings — statuses shown by static styles).
- Haptics duplicated by visual feedback; optional SOS siren has visual flash
  equivalent; voice notes show waveform + duration (visual), and transcripts
  where platform STT allows.

## RTL & localization
- Full RTL mirroring (layout, chevrons, sliders, timeline rails, back gestures);
  map controls mirror; numerals follow locale; QR/phone/OTP fields stay LTR
  islands. Strings budgeted +35 % expansion (German) and tested at −20 % (CJK).
- Arabic gets Jakarta-metric-compatible fallback (e.g. IBM Plex Sans Arabic) with
  matched weights; `display-*` tracking resets to 0 in Arabic.

## Cognitive
- One primary action per screen; consequence-explaining subtitles on every
  destructive/privacy control; plain-language copy (reading level ≈ grade 6);
  icons always paired with labels in navigation.
