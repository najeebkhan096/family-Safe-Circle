# 05 · Home Dashboard & Live Map

## 5.1 Home Dashboard

- **Purpose:** 5-second answer to "is everyone okay?" plus launchpad to everything else.
- **Flow:** default tab. Scroll of cards; every card deep-links to its full screen.
- **Layout (top → bottom, `sp-20` H-padding, `sp-24` section gaps):**
  1. **Header row:** greeting `headline` "Good evening, Najeeb" + date `body-sm`
     `textSecondary`; trailing 40 px own avatar (→ Profile) with notification bell
     icon-button (badged) beside it.
  2. **Family status hero (glass feature card, `sp-20` padding):** left — status line:
     `title-lg` "All 4 safe" with animated Aurora shimmer when true, or "1 alert"
     in `warning`; sub `body-sm` "Everyone is at a known place". Right — avatar
     group stack. Below — horizontal member chips row (avatar 32 + first name +
     status dot), scrollable; tap chip → Member detail.
  3. **Map preview card:** 180 h, `r-lg`, live mini-map (branded tint, all pins,
     non-interactive) with glass "Open map" pill bottom-right; tapping anywhere
     container-transforms into the Live Map tab.
  4. **Quick actions row:** 4 equal tiles (64 h, `r-md`, icon 24 + `label-md`):
     Check in (teal), Invite (primary), Places (violet), SOS (coral outline).
  5. **Alerts section** (only if active): `label-sm` eyebrow "NEEDS ATTENTION";
     notification cards — low battery (amber), geofence exit, offline member;
     swipe-to-dismiss.
  6. **Battery summary card:** row per member: avatar 32, name, battery pill
     (icon + `numeric-md`, color-coded, charging bolt overlay), sorted ascending.
  7. **Today's activity:** stat tiles 2-col grid — Distance, Places visited,
     Trips, Screen-free hint; each with sparkline.
  8. **Recent trips:** horizontal trip-card carousel + ghost "All trips".
  9. **Weather ribbon:** slim glass card — location icon, "Dubai · 41° Sunny",
     tiny forecast icons; purely ambient.
- **Motion:** first-load stagger; parallax: header greeting fades/collapses into
  app bar on scroll; pull-to-refresh halo ring updates all cards.
- **Empty (new user, no members):** hero card becomes invite-focused illustration
  card "Your circle is waiting" + primary "Invite family"; map preview shows only
  self; activity sections hidden, not empty-boxed.
- **Loading:** skeletons for hero, map card (shimmering `mapTint` block), 4 tiles.
- **Error:** offline → cached data + top banner "Showing last known info · 12 min ago".
- **A11y:** hero announces full sentence status; all carousels reachable via
  semantics scroll; quick actions ≥ 64 px targets.

## 5.2 Live Map

- **Purpose:** the heart of the app — real-time family map, always ≤ 1 tap from anywhere.
- **Layout:**
  - Full-bleed branded map (`mapTint`), edge-to-edge behind status bar (glass scrim
    top for legibility).
  - **Top-left:** circular glass back/menu; **top-center:** circle-switcher pill
    (glass, circle emoji + name + chevron → bottom sheet listing circles);
    **top-right:** column of glass icon buttons — layers (map type sheet: Standard /
    Satellite / Traffic toggles as cards), compass (appears when rotated, tap = north).
  - **Right-bottom stack** above sheet: recenter (target icon; states: free /
    follow-me / follow-member) and zoom on tablets.
  - **Member pins:** Halo teardrop avatars (see foundations); speed pill attaches
    when moving ("62 km/h", amber if over limit); clusters = counted Aurora circle.
  - **Place markers:** category circles; geofence radii render as `primary @ 12%`
    fill + 1.5 dp dashed stroke when relevant.
  - **Bottom member sheet:** glass, detents at 96 px (peek: horizontal member-card
    rail) / 320 px (member list) / 85 % (selected-member mini-profile: avatar 64,
    status, address `body-md`, battery/speed/updated chips row, actions row —
    Navigate (opens external maps), Message, History, Ring device).
- **Interaction:** tap pin ⇄ selects card (bidirectional sync + camera focus);
  long-press map → "Add place here?" glass toast-action; two-finger rotate shows
  compass; follow-mode auto-cancels on manual pan (toast "Following paused").
- **Motion:** per [03-motion.md](03-motion.md) map section — interpolated movement,
  update pulses, trail fades, cluster radiation, spring camera.
- **Empty:** no members sharing → self pin + glass card "It's quiet here — invite
  your family" + invite CTA.
- **Loading:** map placeholder grid; pins pop staggered.
- **Error:** location permission lost → full-width bottom banner card (coral icon,
  "Location is off — your family can't see you", primary "Fix"); tiles failing →
  cached tiles + offline chip top-center "Last updated 09:12".
- **A11y:** every pin is a semantic button "Maya, at School, battery 82 %, updated
  2 min ago"; member rail is the accessible alternative to map gestures; all
  gestures have button equivalents.
