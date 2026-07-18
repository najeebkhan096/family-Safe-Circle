# 06 · Family, Places, Geofences & SOS

## 6.1 Family Members

- **Purpose:** roster with at-a-glance vitals; entry to member detail.
- **Layout:** large app bar "My Circle" + trailing view-toggle icon (grid/list,
  animated crossfade) and "+ Invite" ghost. Search bar. Sort chips row (Nearest ·
  Battery · Name).
  - **List view:** member tiles (76 h) — avatar 52 Halo, name `title-md`,
    status `body-sm` ("Home · just now" / "Driving · 62 km/h"), trailing column:
    distance `numeric-md` + battery pill.
  - **Grid view:** 2-col cards 156 h — avatar 64 centered, name, status chip,
    bottom row battery + distance; online dot on ring.
- **Interaction:** tap → container-transform to Member Detail; long-press → context
  menu (Message / Navigate / History / Mute alerts).
- **Empty:** illustration "No one here yet" + primary Invite. **Loading:** 5 skeleton
  tiles. **Error:** cached list + stale banner.
- **A11y:** toggle announces layout; tiles read full status sentence.

## 6.2 Member Detail

- **Purpose:** everything about one person.
- **Layout:** collapsing hero (240 dp): blurred map of their location as background
  under glass; avatar 96 Halo center, name `headline`, status chip; collapses to
  56 dp bar (avatar 32 + name). Quick actions row: Message · Navigate · Call ·
  More (44 px tonal icon buttons). Then cards:
  1. **Live card:** mini-map 160 h with their pin + address `body-md` + "since 3:40 PM".
  2. **Vitals row:** 3 stat tiles — Battery (pill + charging state), Speed
     (`numeric-lg`, "—" when still), Last update.
  3. **Today timeline:** timeline cards (place icon nodes) "Home 7:10 → School 7:42";
     ghost "Full history".
  4. **Trips today:** trip-card list (top 3).
  5. **Emergency contacts:** contact tiles with call icon-buttons.
- **Interaction:** live card → Live Map following them; timeline entries → Location
  History pre-scrolled to that event.
- **States:** sharing paused → hero shows dashed ring + "Sharing paused" chip, live
  card replaced by info card explaining privacy; loading = hero + 3 skeleton cards;
  error = last-known banner.
- **A11y:** hero collapse keeps name announced; actions labeled with member name
  ("Call Maya").

## 6.3 Location History

- **Purpose:** where a member has been; replayable.
- **Layout:** app bar with member switcher (avatar pill + chevron). **Date strip:**
  horizontal 7-day selector (44 px circles, selected = Aurora) + calendar icon →
  date-picker sheet. Below: **segmented control** "Timeline / Map".
  - *Timeline:* grouped timeline cards — place stays (icon, name, duration chip,
    time range) alternating with travel segments (mode icon, distance, duration,
    avg speed). Day stats header: 3 inline stat chips (Distance · Time out · Places).
  - *Map:* full route polyline (gradient by speed: teal slow → amber fast), stop
    markers numbered; **replay bar** bottom glass card: play/pause, scrubber with
    time bubble, speed toggle (1×/4×/16×); avatar glides the route on play.
- **Interaction:** tap stay card ⇄ focuses map marker; charts button in app bar →
  day statistics sheet (hourly distance bar chart, speed line chart).
- **Empty:** "No history for this day" illustration + hint about sharing settings.
- **Loading:** date strip live, timeline skeletons. **Error:** retry card.
- **A11y:** replay controls are standard buttons; scrubber adjustable via a11y
  actions ("increment 5 min"); speed-gradient info conveyed in labels not just color.

## 6.4 Saved Places

- **Purpose:** manage named places (Home, School, Office…).
- **Layout:** app bar "Places" + FAB "+ Add place" (Aurora, extended). Cards list:
  each 88 h — leading 48 px category icon tile (Home teal, School violet, Office
  primary, Hospital coral, Custom gray), name `title-md`, address `body-sm`
  1-line, trailing member-avatars mini-stack (who has alerts) + chevron.
  Map strip header (120 h, all places pinned, decorative).
- **Add/Edit place (sheet, 92 %):** search field w/ suggestions → map picker (pin
  fixed center, map moves) → **radius selector**: circle overlay scales live with
  radius slider (50–500 m, bubble label) → name field + icon/category chips grid →
  per-member alert toggles (arrive/leave switch rows) → primary "Save place".
- **Interaction:** swipe card left → Edit / Delete (delete = confirmation dialog);
  tap → edit sheet prefilled.
- **Empty:** illustration + starter suggestions chips ("Add Home", "Add School") that
  pre-seed the sheet. **Loading:** 4 skeletons. **Error:** retry.
- **A11y:** radius slider announces meters; map picker offers address search as
  non-gestural path.

## 6.5 Geofence Management

Integrated with Places (a geofence = alerts on a place) plus standalone screen for
overview: app bar "Alerts & Zones"; toggle-all row; per-place expansion cards showing
per-member arrive/leave switch matrix (rows = members with avatar 32, columns arrive/
leave). Custom notification text field per zone ("Maya arrived at School 🎒").
Muted zones show dashed icon tiles. States mirror Places.

## 6.6 SOS

- **Purpose:** fastest possible help signal; impossible to trigger accidentally,
  impossible to miss.
- **Layout (dedicated screen via nav center or long-press anywhere on nav):**
  dimmed `bg` with coral radial glow center. Center: **SOS button** 88 px (see
  components) inside 3 concentric idle rings; `title-lg` "Hold to send SOS";
  `body-md` `textSecondary` "Alerts your circle and emergency contacts with your
  live location". Bottom: emergency-contact avatar row + ghost "SOS settings"
  (silent-mode toggle, countdown length, history link).
- **Flow:** long-press 1.2 s (ring fills around finger) → **countdown state:** whole
  screen turns coral-tinted; giant `display-lg` numerals 5→0; huge full-width
  "CANCEL" secondary button (white on coral, 64 h — cancel is the *easy* action);
  each second = heavy haptic. → **Sent state:** checkmark morph, "Help is on the
  way to your circle", live-sharing card (map, "LIVE" badge, sharing-with avatar
  row), ghost "Mark as safe" (→ confirmation + notifies all).
- **SOS received (other members):** full-screen takeover — coral hero, sender avatar
  with pulsing ring, "Maya needs help", live map card following them, actions:
  Call (primary), Navigate, "I'm on my way" quick-reply chips.
- **History:** list of past SOS events (timeline cards, resolved chips).
- **A11y:** button works with switch access via distinct confirm dialog; countdown
  announced each second; haptic + visual + audio (siren optional in settings)
  redundancy; never color-only.
