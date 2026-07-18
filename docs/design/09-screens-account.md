# 09 · Subscription, Settings, Privacy, Search & Profile

## 9.1 Subscription

- **Purpose:** convert without dark patterns; premium should *look* premium.
- **Layout:** hero on `bgGradient` + faint sunset-gradient aurora glow: crown-halo
  illustration, `display-sm` "Protect them further", `body-lg` sub. **Plan cards**
  (horizontal pager, active card scales 1.0 / others 0.94 @ 70 % opacity):
  - **Free** card: `surface`, feature checklist (checks `success`, locked rows
    `textTertiary` lock icons).
  - **Premium** card: 1.5 dp sunset-gradient border + "MOST POPULAR" badge; price
    `display-sm` + "/month" `body-sm`; billing toggle (Monthly/Yearly segmented,
    yearly shows "-33 %" success chip); full checklist (30-day history, unlimited
    places, driving reports, priority SOS routing).
  - **Comparison table** below: sticky feature column, ✓/— matrix, premium column
    tinted.
- **Purchase flow:** primary "Start free trial" → platform purchase sheet → success
  screen: halo-ripple celebration, "Welcome to Premium", confetti-free shimmer,
  primary "Explore features". Restore purchases ghost + legal `body-sm` footer
  (price, renewal, cancel terms — always visible, never hidden).
- **States:** trial active → hero shows countdown chip; purchase error → dialog with
  retry + support link; loading prices → skeleton price blocks.
- **A11y:** pager cards focusable individually; toggle announces savings; no
  countdown-pressure timers anywhere.

## 9.2 Settings

- **Layout:** large app bar "Settings". Profile header card (avatar 64, name, phone,
  chevron → Profile). Grouped sections (`label-sm` eyebrows, settings rows per
  [02](02-components.md)):
  - **Circle:** Manage circle · Invite · Leave circle (coral text row).
  - **Privacy:** Privacy controls · Permissions (rows show live status chips:
    "Always" success / "Denied" coral, tap → OS settings via primer) · Security
    (biometric lock toggle, active sessions).
  - **Preferences:** Notifications (master + per-category switch matrix) · Theme
    (sheet: System/Light/Dark preview cards with mini mockups) · Language (sheet w/
    search, RTL flagged) · Units (km/mi segmented).
  - **Data:** Data usage (chart card: MB by week, low-data-mode toggle) · Clear
    cache (size label).
  - **Support:** Help center · Contact us · About (version, licenses, animated logo
    easter egg on 5 taps).
  - Sign out (coral row) → dialog.
- **States:** rows never skeleton — settings render instantly from cache; unsynced
  changes show tiny sync spinner trailing.

## 9.3 Privacy Controls

- **Purpose:** the trust screen — clarity over cleverness.
- **Layout:** hero glass card: shield-halo icon, "You're visible to 3 people"
  `title-lg`, live avatar row. Sections:
  1. **Who can see me:** per-member rows — avatar, name, visibility switch; off →
     ring goes dashed on *their* devices (copy explains this).
  2. **Sharing modes:** three option cards (radio behavior): **Live** (default,
     aurora), **Pause 1 hour** (amber, countdown chip when active), **Invisible**
     (gray, dashed illustration; body copy: "Your circle will see that you've gone
     invisible — never fake data"). Honesty is the design principle: no ghost-mode
     deception.
  3. **Precision:** Exact / Approximate (~1 km) segmented with map preview blurring
     accordingly.
  4. **Background tracking:** explainer card + OS-status chip + battery-impact note.
  5. **Blocked users:** tiles + unblock ghost.
- **Motion:** switching modes animates own map pin preview inside the hero card.
- **A11y:** every toggle explains consequence in its subtitle; state changes
  announced.

## 9.4 Search (global)

- **Entry:** search bar on Home/app bar icon → full-screen search (container
  transform, keyboard auto-up).
- **Layout:** glass search field top + cancel ghost; scope chips (All · Members ·
  Places · Trips · History). **Pre-query:** recent searches (tappable history rows,
  clear-all) + quick-jump member avatar row. **Results:** sectioned lists with
  headers + "See all"; matches highlighted `primaryContainer`; member results show
  live status; trip results show route thumbs; empty-results state: telescope
  illustration "No matches for 'x'".
- **Interaction:** debounced instant results (skeleton rows shimmer during fetch);
  arrow-key/keyboard navigable (tablets).

## 9.5 Profile (own)

- **Layout:** hero: avatar 96 + camera-edit badge (bottom-right 28 px Aurora circle);
  name `headline`; joined-date `body-sm`. Cards:
  1. **Contact info:** editable rows (name, phone w/ verify chip, email).
  2. **Emergency contacts:** reorderable tiles (drag handle), add-row → contact
     picker sheet; max 3, primary-starred first.
  3. **Medical info** (optional, lock icon + "Visible to your circle in SOS only"):
     blood type chips, allergies field, conditions field, meds field.
  4. Danger zone: Delete account (coral row → double-confirmation dialog typed
     "DELETE").
- **Edit mode:** rows become inline text fields with save/cancel bar sliding up;
  unsaved-changes guard dialog on back.
- **States:** avatar upload → ring becomes progress arc; failure → retry chip.
- **A11y:** drag-reorder has move-up/down a11y actions; medical fields clearly
  labeled optional.
