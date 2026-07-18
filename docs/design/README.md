# Halo Design System — FamilySafeCircle

**Version 1.0 · July 2026 · Design specification (no implementation)**

Halo is the design language for FamilySafeCircle: a premium family-tracking app built to
out-class Life360 on polish, warmth, and clarity. The name is the concept — *a soft ring of
light around the people you love*. Every visual decision flows from three principles:

1. **Calm confidence** — safety apps must never feel anxious. Deep, quiet surfaces; alarm
   color (coral) is reserved *exclusively* for genuine emergencies so it never cries wolf.
2. **Living glass** — content floats on frosted, translucent layers above an ever-present
   map. The map is the app's "wallpaper"; UI is glass placed on top of the world.
3. **One gesture away** — every core action (find someone, message them, SOS) is reachable
   in ≤ 2 taps from anywhere. Motion always explains *where things came from*.

## Signature moves (what makes Halo instantly recognizable)

- **The Halo Ring** — every avatar sits inside a 2.5 dp gradient ring whose color encodes
  live status (online = aurora gradient, driving = amber sweep, SOS = pulsing coral,
  offline = static gray). It appears on map pins, cards, chat, everywhere.
- **The Aurora Gradient** — `#5A5FF0 → #22C8E5` at 135°. Used only for hero moments:
  primary CTA, active states, the family "all safe" indicator. Never for large backgrounds
  in light theme; in dark theme it appears as a faint radial glow behind key content.
- **Glass sheets over the map** — bottom sheets and cards use 24 px blur + 72–84 % surface
  opacity, 1 px inner border of white @ 8 %, so the map always breathes through.
- **Squircle geometry** — continuous (superellipse) corners on all cards and avatars,
  matching iOS `continuous` curvature; Flutter: `ContinuousRectangleBorder`-equivalent
  radii from the radius scale in [01-foundations.md](01-foundations.md).

## Document map

| File | Contents |
|---|---|
| [01-foundations.md](01-foundations.md) | Color (light + dark), typography, spacing, grid, radius, elevation, icons, illustration style, responsive rules |
| [02-components.md](02-components.md) | Every reusable component spec |
| [03-motion.md](03-motion.md) | Duration/easing tokens, all animation specs |
| [04-screens-launch-auth.md](04-screens-launch-auth.md) | Splash, onboarding, welcome, login, register, OTP, profile creation |
| [05-screens-home-map.md](05-screens-home-map.md) | Home dashboard, live map |
| [06-screens-family.md](06-screens-family.md) | Members, member detail, location history, saved places, geofences, SOS |
| [07-screens-trips-insights.md](07-screens-trips-insights.md) | Trips, driving insights, reports |
| [08-screens-communication.md](08-screens-communication.md) | Notifications, family chat, invite members |
| [09-screens-account.md](09-screens-account.md) | Subscription, settings, privacy controls, search, profile |
| [10-states-dialogs.md](10-states-dialogs.md) | Empty states, error screens, loading/skeleton system, dialogs |
| [11-accessibility.md](11-accessibility.md) | A11y, RTL, contrast, touch targets |

## How to read screen specs

Every screen follows the same template: **Purpose → Flow → Layout → Hierarchy → Interaction
→ Motion → States (empty/loading/error) → A11y notes**. All numbers reference tokens from
foundations (e.g. `sp-16` = 16 px spacing, `r-lg` = 20 px radius, `E2` = elevation level 2,
`title-lg` = typography token). A Flutter developer should never need to invent a value.

## Consistency contract (checked across all 30+ screens)

- Screen horizontal padding is always `sp-20`; never `sp-16` or `sp-24`.
- Section gaps are always `sp-24`; intra-card gaps `sp-12`.
- All top-level cards: `r-lg` (20), `E1` shadow, surface `card` token.
- All bottom sheets: `r-xl` (28) top corners, glass treatment, 40×4 grabber.
- Primary buttons: 56 px tall, Aurora gradient, `r-md` (16), label `label-lg`.
- Every avatar everywhere carries the Halo Ring status treatment.
- Coral (`error`/SOS) appears only for emergencies + destructive actions.
- Every list screen defines skeleton, empty and error states; none omitted.
