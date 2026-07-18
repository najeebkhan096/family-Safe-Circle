# 03 · Motion Design

Motion in Halo is **physical, quiet, and explanatory**. Nothing bounces for fun; everything
that moves tells you where it came from or what changed. All motion respects
`MediaQuery.disableAnimations` / "reduce motion" → durations collapse to 80 ms fades.

## Tokens

| Token | Value | Use |
|---|---|---|
| `dur-instant` | 90 ms | State color changes, hovers |
| `dur-fast` | 160 ms | Chips, toggles, focus rings |
| `dur-base` | 240 ms | Cards, sheets, most transitions |
| `dur-slow` | 360 ms | Page transitions, hero moves |
| `dur-xslow` | 600 ms+ | Celebrations, score reveals |
| `ease-out-quint` | (0.22, 1, 0.36, 1) | Default entrances |
| `ease-in-out` | (0.65, 0, 0.35, 1) | Position/shared-axis moves |
| `ease-out-back` | (0.34, 1.4, 0.64, 1) | Playful pops (chips, pins, FAB) |
| `spring-soft` | damping 18, stiffness 180 | Sheets, draggables, map camera |

## System-wide choreography

- **Page transitions:** shared-axis horizontal (siblings), fade-through (bottom-nav tab
  change, 90 ms out / 210 ms in), container-transform for card→detail (member card
  morphs into member-detail header; trip card into trip map). Back = reverse.
- **Bottom nav:** icon does 0.9→1.0 `ease-out-back` pop + Aurora pill slides to the
  active item; SOS center button breathes (scale 1.00→1.03, 3 s loop).
- **Bottom sheets:** `spring-soft` slide-up with scrim fade; snap between detents with
  velocity; overdrag stretches content 4 % (iOS-style rubber band).
- **Lists:** first load staggers items 30 ms apart, each fades up 12 px (`dur-base`);
  never on subsequent visits.
- **Card expansion:** container transform `dur-slow`, content cross-fades at 40 %.
- **Buttons:** press = scale 0.97 (110 ms); release springs back; success actions can
  morph the button into a ✓ circle (checkmark path draws in 300 ms).
- **Skeleton → content:** skeleton fades out while real content fades up 8 px, 200 ms,
  per-item; no full-screen swap.
- **Pull-to-refresh:** halo-ring draw (see components).
- **Snackbar/toast:** translate+fade from bottom/top, `dur-base`.
- **Error shake:** translateX ±6/±4/±2 px, 300 ms total + error haptic.
- **Swipe gestures:** list swipe reveals action background at 25 % threshold with icon
  pop; full-swipe (70 %) commits with haptic; chat bubbles swipe-to-reply with 12 px
  spring resistance.

## Map-specific motion

- **Marker movement:** positions interpolate over reported intervals (never teleport);
  heading rotates smoothly; moving members leave a fading 20-point trail (Aurora, 40→0 %
  opacity over 30 s).
- **Marker update pulse:** on fresh location, a soft ring expands from the pin
  (0→28 px, fade, 700 ms).
- **Pin appearance:** drop + `ease-out-back` scale from 0.6, staggered 40 ms.
- **Cluster split/merge:** child pins radiate out from cluster center (`dur-base`).
- **Camera:** all moves use spring animation ≤ 800 ms; "recenter" arcs (zoom-out-in
  curve) rather than linear pan.
- **Selection:** selected pin scales 1.15 + E-glow; sheet card auto-scrolls into view.
- **Route replay:** polyline draws point-by-point; playhead avatar glides along it;
  scrubber drag scrubs position 1:1 with haptic ticks at stops.

## Signature moments

- **Splash:** see [04](04-screens-launch-auth.md) — logo ring draws (600 ms), fills
  Aurora, wordmark letters rise, then the ring **expands to become the map viewport
  border** as the app opens (splash → home in one continuous motion, total ≤ 1.6 s).
- **"All safe" moment (dashboard):** when every member is at a known place, the family
  status header sweeps a slow Aurora shimmer once + gentle success haptic.
- **SOS countdown:** ring depletes around the button (5 s), deep pulsing haptic each
  second, background dims to coral-tinted scrim; cancel = ring refills fast (200 ms).
- **Geofence arrival toast:** place icon pops in toast with confetti-free "ring ripple".
- **Driving score reveal:** arc animates 0→score with count-up numerals (`dur-xslow`,
  ease-out), tier color crossfades at thresholds.
- **Onboarding parallax:** illustration layers move at 0.5×/0.75×/1× of page scroll;
  page dots morph width (8→24 px pill).
- **Invite success:** QR card flips 180° to reveal "Waiting for Maya…" state with
  orbiting dots.
