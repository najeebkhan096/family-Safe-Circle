# 04 · Launch & Authentication Screens

Tokens per [01-foundations.md](01-foundations.md); components per [02-components.md](02-components.md).

## 4.1 Splash

- **Purpose:** brand moment + session bootstrap (< 2 s hard budget).
- **Layout:** full-bleed `bgGradient` (dark variant gets faint aurora radial top-center).
  Centered 96 px logo: a halo ring encircling two abstract figures. Wordmark
  "FamilySafeCircle" `title-lg` below at `sp-16`. Bottom `sp-48`: 3-dot progress
  (only if load > 800 ms). No version text, no spinner by default.
- **Motion:** ring stroke draws (600 ms `ease-out-quint`) → fills Aurora gradient →
  wordmark letters rise 8 px staggered 20 ms → ring expands outward to transition into
  the next screen (continuous morph, no cut).
- **States:** offline at boot → after 3 s, slide-up `body-sm` "Waiting for connection…"
  with retry after 10 s. Update-required → dialog per [10](10-states-dialogs.md).
- **A11y:** announces "FamilySafeCircle, loading"; honors reduced motion (static logo,
  fade only).

## 4.2 Onboarding (4 pages + permissions)

- **Purpose:** value, trust, and permission priming before any signup friction.
- **Flow:** Splash → O1 Live location ("See your family on one beautiful map") → O2
  Safety alerts (geofences/battery) → O3 SOS ("Help is one press away") → O4 Privacy
  ("You decide who sees you, always") → permission primers → Welcome. Skippable from
  page 1 (top-right ghost button "Skip").
- **Layout (each page):** top 55 % = soft-dimensional illustration on `bgGradient` with
  3-layer parallax; bottom 45 % = `display-lg` headline (max 2 lines), `body-lg`
  `textSecondary` sub (max 3 lines), both left-aligned at `sp-20`. Bottom bar: page
  dots (morphing pill) left, 56 px circular Aurora next-arrow FAB right; last page
  swaps FAB → full-width primary "Get started".
- **Permission primers:** never fire the OS dialog cold. Each (Location → Notifications
  → Motion/Activity) gets a glass card page: 64 px icon tile, `title-lg` benefit-first
  copy ("So your family can find you if it matters"), bullet rows with `success` checks,
  primary "Allow" + ghost "Not now". O4 explicitly shows the privacy toggles preview.
- **Motion:** swipe parallax; illustrations idle-loop subtly (breathing, 4 s);
  next-arrow morphs into "Get started" via container transform.
- **A11y:** dots have labels "Page 2 of 4"; illustrations marked decorative; swipe
  alternatives via arrow button.

## 4.3 Welcome

- **Layout:** top 50 %: looping ambient map animation (branded `mapTint`, three demo
  Halo pins drifting) under a bottom-up `bg` gradient fade. Logo 56 top-left safe-area.
  Bottom stack at `sp-20`: `display-sm` "Keep your circle close.", `body-lg` sub,
  primary "Create account", outline "Sign in", then divider "or", 52 px social buttons
  row: Google + Apple (`surface`, 1.5 dp `border`, brand glyphs). Legal `body-sm`
  `textTertiary` links bottom.
- **Motion:** stack fades up staggered on entry; map animation continuous.

## 4.4 Login

- **Layout:** large app bar "Welcome back". Fields (email, password w/ visibility
  toggle) at `sp-16` gaps; "Forgot password?" ghost right-aligned `sp-8` under
  password; primary "Sign in" pinned above keyboard (`sp-16` inset, animates with
  keyboard); divider; social row; footer "New here? **Create account**".
- **Interaction:** inline validation on blur; submit disables + spinner-in-button;
  wrong credentials → field shake + error helper (never a dialog). Biometric chip
  ("Sign in with Face ID", `primaryContainer`) appears when previously logged in.
- **Error/offline:** top slim banner `errorContainer` "No connection — check your
  network", retry inline.

## 4.5 Register

- Same shell as Login. Fields: Name, Email, Password with **live strength meter**
  (6 dp bar under field: coral→amber→aurora + `body-sm` hint). Checkbox row for
  terms (must check; error shakes checkbox row). Primary "Continue" → OTP.

## 4.6 Phone OTP

- **Layout:** back icon; illustration-sized icon tile (chat-bubble+shield) 64;
  `headline` "Verify your number"; `body-md` "We sent a code to **+971 ·· ··· ·96**"
  with ghost "Edit"; 6 OTP boxes centered `sp-32` below; resend row: `body-sm`
  "Resend code in 0:24" (tabular countdown) → becomes ghost button; primary "Verify"
  auto-triggers when 6th digit entered.
- **States:** wrong code → boxes flash `error` + shake + clear; success → borders
  flash `success`, auto-advance 300 ms later. SMS autofill supported.

## 4.7 Forgot password

- Single email field + primary "Send reset link". Success replaces form with
  success illustration + "Check your inbox" + ghost "Open email app" +
  `body-sm` resend countdown. Error states inline.

## 4.8 Create profile (post-signup, 2 steps)

- **Step 1 — You:** progress pill "1 of 2" top. Avatar picker: 112 px dashed-ring
  circle, tap → bottom sheet (Camera / Library / 8 preset gradient avatars in a grid).
  Name (prefilled), relationship-role chips ("Parent" "Child" "Guardian" "Family"),
  optional birthday (date picker).
- **Step 2 — Your circle:** choice cards (two large `r-lg` feature cards):
  **Create a new circle** (Aurora icon tile) or **Join with invite code** (teal tile,
  opens code field/QR scanner). Creating asks circle name + emoji badge picker.
- **Motion:** steps use shared-axis; completing → confetti-free "halo ripple" +
  transition straight onto Home dashboard with the map already centered on the user.
- **A11y:** avatar picker fully keyboard/screen-reader operable; chips are toggle
  buttons with state announced.
