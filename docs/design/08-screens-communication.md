# 08 · Notifications, Family Chat & Invites

## 8.1 Notifications

- **Purpose:** consolidated, filterable event feed.
- **Layout:** large app bar "Activity" + trailing "Mark all read" ghost + filter
  icon (sheet: type checkboxes — Places · Battery · SOS · Trips · System; member
  chips). Search bar. Feed grouped by day (sticky `label-sm` headers "TODAY").
  Notification cards (see [02](02-components.md)): semantic icon tile encodes type
  (place teal, battery amber, SOS coral, trip primary, system gray); title
  `body-lg` with **bold** entities ("**Maya** arrived at **School**"); time
  `body-sm`; unread = primary dot + tinted surface. Consecutive same-type events
  collapse into a stack card ("3 place updates" + avatar mini-stack, tap expands
  in-place with stagger).
- **Interaction:** tap → deep-link (member, trip, place); swipe right = mark read
  (aurora sweep), swipe left = delete (coral); undo snackbar 5 s.
- **Empty:** bell illustration "All caught up ✨" (+ different copy if filters hide
  items: "Nothing matches your filters" + clear-filters ghost).
- **Loading:** 6 card skeletons. **Error:** retry card; push-permission-off →
  persistent slim banner "Notifications are off" + Fix.
- **A11y:** unread state announced; swipe actions exposed as custom a11y actions.

## 8.2 Family Chat

- **Conversation list:** app bar "Chat"; circle group chat pinned first (circle
  emoji avatar, last message preview, unread badge); then member DMs (Halo avatars
  double as presence). Search bar filters.
- **Chat screen:**
  - App bar: avatar 36 + name `title-md` + presence `body-sm` ("Online" teal /
    "At School"); trailing call + map-pin (jump to them on map) icons.
  - **Bubbles:** own = Aurora-tinted `primaryContainer`, `r-lg` with 4 px tail
    corner, right-aligned; others = `surface` E1 left; text `body-lg`; timestamp +
    read receipts (✓✓ primary) `body-sm` inside-bottom. Grouped bubbles tighten to
    `sp-4` and merge corners.
  - **Rich messages:** location share = mini-map bubble (160 h) with live badge if
    ongoing + "Navigate" chip; images = `r-md` grid (2×2 max + "+n"); voice notes =
    waveform bubble (44 h, play button, scrubbable waveform bars `primary`,
    duration tnum); files = doc tile bubble.
  - **Composer:** glass bar bottom (`sp-12` padding): plus button → attachment
    sheet (grid: Camera · Photos · Location · Live location · File · Voice); text
    field (pill, grows to 5 lines); mic morphs → send (Aurora circle) when text
    exists. Slide-up-to-lock voice recording w/ elastic red cancel-slide.
  - **Typing indicator:** avatar 24 + 3-dot wave bubble. **Presence:** ring states.
- **Interaction:** swipe bubble → reply-quote (spring resistance per motion doc);
  long-press → glass context menu (React 👍❤️😂, Reply, Copy, Delete); reactions
  render as mini-pills on bubble corner.
- **Empty (new chat):** greeting illustration + starter chips ("👋 Say hi",
  "📍 Share location"). **Loading:** 5 alternating bubble skeletons. **Error:**
  failed message = coral "!" + tap-to-retry; offline banner with queued state
  ("Will send when online").
- **A11y:** messages announced with sender + time; voice notes get duration labels;
  reactions accessible via long-press menu equivalents.

## 8.3 Invite Members

- **Purpose:** frictionless family onboarding — QR-first.
- **Layout:** app bar "Invite to circle". Hero **QR card** (`r-lg`, white always for
  scan contrast, E2): large QR (240) with logo center, circle name beneath
  `title-md`, animated dashed Aurora border. Below: **invite code** pill
  ("HALO-8FK2" `numeric-lg` letter-spaced, tap = copy + haptic + ✓ morph).
  Actions row: Share link (primary) · Message (tonal) · Email (tonal) — all via
  system share targets. Ghost "Scan someone's code" → full-screen scanner (viewfinder
  with animated corners + Aurora scan-line sweep, torch toggle).
- **Pending invitations section:** tiles — grayed dashed-ring avatar placeholder,
  contact name/number, "Sent 2 d ago" `body-sm`, trailing Resend ghost + ✕;
  accepted → tile flips to real avatar + success tint, moves to roster.
- **Motion:** QR card flips to "Waiting for {name}…" orbiting-dots state after a
  share (per [03](03-motion.md)); code regenerates with dissolve.
- **States:** empty pending section hidden entirely; camera-permission denied →
  inline primer card; expired invite → amber chip + regenerate.
- **A11y:** code readable character-by-character; QR has share-link fallback;
  scanner offers manual code entry field.
