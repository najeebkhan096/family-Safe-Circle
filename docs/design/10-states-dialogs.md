# 10 · Empty States, Errors, Loading & Dialogs

## 10.1 Empty-state system

Anatomy (centered, max-width 320): illustration (soft-dimensional, ≤ 200 h) →
`title-lg` headline (warm, ≤ 5 words) → `body-md` `textSecondary` (1–2 lines,
action-oriented) → primary or tonal CTA → optional ghost secondary. Vertical rhythm:
`sp-24 / sp-8 / sp-24 / sp-12`. Illustrations idle-animate subtly (4 s loops);
static under reduced motion.

| Context | Headline | CTA |
|---|---|---|
| No family | "Your circle is waiting" | Invite family |
| No trips | "No trips yet" | copy explains auto-detection; no CTA |
| No notifications | "All caught up ✨" | none |
| No history (day) | "A quiet day" | Pick another date (ghost) |
| No places | "Make places meaningful" | Add Home / Add School seed chips |
| No search results | "No matches for '…'" | Clear filters (ghost) |
| No internet (full-screen) | "You're offline" | Retry + "Showing cached data" note |
| GPS disabled | "We can't see the map" | Turn on location (→ OS) |

## 10.2 Error screens (full-screen, same anatomy, distinct illustrations)

- **Location permission denied:** compass illustration; explains consequence to
  *family* ("Your circle can't see you"); primary "Open settings", ghost "Continue
  limited". Persistent amber banner app-wide while degraded.
- **Network error:** cloud illustration; auto-retry with animated countdown chip
  ("Retrying in 5…"); manual Retry primary. Partial failures prefer inline retry
  cards over full-screen.
- **GPS off:** satellite illustration + system-settings deep-link.
- **Session expired:** lock illustration; "Sign in again" primary; preserves intended
  destination after re-auth.
- **Unexpected error:** friendly broken-halo illustration; "Something went sideways";
  Retry + "Report a problem" ghost (pre-filled diagnostics consent sheet); error
  code `body-sm` `textTertiary` bottom.

## 10.3 Loading system (summary — full specs in [02](02-components.md))

Hierarchy of preference: **skeleton (structure known) → shimmer cards (list) →
spinner (small inline) → full-screen halo spinner (cold start only)**. Rules:
skeletons mirror final geometry exactly; appear only after 200 ms delay (avoid
flash); replaced via per-item crossfade; buttons load in-place (label→spinner,
width fixed); map uses tinted placeholder + staggered pin pop; progress bars for
determinate work only (uploads, report generation).

## 10.4 Dialog specs (component in [02](02-components.md))

| Dialog | Icon tile | Title / body | Buttons (bottom = primary position) |
|---|---|---|---|
| Delete confirmation (place/trip/message) | coral trash | "Delete {name}?" / "This can't be undone." | Cancel (ghost) · Delete (destructive) |
| Leave family | coral door | "Leave {circle}?" / consequences: history & sharing removed | Cancel · Leave (destructive) |
| SOS confirm (switch-access path) | coral shield | "Send SOS now?" / who gets alerted | Cancel (large) · Send SOS (destructive) |
| Logout | gray logout | "Sign out?" / "You'll stop sharing location." | Cancel · Sign out (destructive) |
| Location permission primer | primary pin | benefit-first copy + bullet checks | Not now (ghost) · Allow (primary) |
| Premium upgrade | sunset crown | contextual feature hook ("See 30 days of history") + mini feature list | Maybe later (ghost) · Try Premium (sunset-gradient primary) |
| Delete account | coral warning | typed "DELETE" confirmation field | Cancel · Delete forever (destructive, disabled until typed) |

Behavior: scrim tap dismisses non-destructive dialogs only; destructive dialogs
require explicit button; all dialogs enter scale 0.94→1 + fade (`dur-base`,
`ease-out-quint`); focus lands on the *safe* action first.
