# 07 · Trips, Driving Insights & Reports

## 7.1 Trips

- **Purpose:** browsable log of every drive/journey per member.
- **Layout:** app bar "Trips" + member-switcher avatar pill; filter chips (All ·
  Driving · Walking · This week). List grouped by day (`label-sm` sticky date
  headers): trip cards (96 h — route thumbnail, "Home → School" `title-md`,
  meta `body-sm` "7:42 AM · 12 min · 8.4 km", trailing score ring 36).
- **Empty:** illustration "No trips yet — drives appear here automatically".
- **Loading:** 4 trip-card skeletons per group. **Error:** retry card.

## 7.2 Trip Detail

- **Layout:** top 45 % map with full route (speed-gradient polyline, start dot teal /
  end pin primary, stop markers amber-numbered); glass back button. Sheet (55 %,
  draggable to 90 %):
  1. Header: "Home → School" `title-lg`, date `body-sm`, driving-score ring 56 right.
  2. **Stat grid 2×2:** Distance · Duration · Avg speed · Top speed (stat tiles;
     top speed turns `warning` if over limit).
  3. **Replay row:** primary-tonal "▶ Replay trip" (activates map playhead + scrubber
     per [06 §6.3](06-screens-family.md)).
  4. **Events timeline:** harsh brake (coral node), rapid acceleration (amber),
     speeding segment, phone-use (if enabled) — each tappable → focuses map point.
  5. **Stops list:** place tiles with dwell durations.
  6. Footer stat chips: fuel estimate ("≈ 0.7 L · AED 2.1", `body-sm` `textTertiary`
     with info tooltip on tap).
- **A11y:** every map event mirrored in the timeline list; replay scrubber has
  increment actions.

## 7.3 Driving Insights

- **Purpose:** gamified-but-calm driving safety overview per member.
- **Layout:** member switcher; hero **score card** (glass, `sp-20`): driving-score
  ring 120 px animated (count-up per [03](03-motion.md)), tier label chip beneath
  ("Excellent driver" aurora / "Needs attention" amber), `body-sm` weekly delta
  ("▲ 4 vs last week"). Segmented control "Week / Month". Then:
  1. **Trend chart card:** 7/30-point line chart of daily scores, Aurora stroke,
     tap-tooltips.
  2. **Event breakdown:** 4 stat tiles — Harsh braking · Acceleration · Speeding ·
     Night drives, each count + mini bar sparkline + delta chip; tap → filtered
     event list sheet.
  3. **Speed violations card:** worst 3 rows (road name, "82 in 60 zone", date) with
     map-thumb leading.
  4. **Monthly report teaser** card → Reports.
- **Empty:** "Insights unlock after the first drive" illustration + how-it-works
  ghost. **Loading:** ring skeleton pulses. **Error:** cached + banner.
- **A11y:** score announced as sentence with tier; charts have data-table semantics
  alternative (long-press → values list).

## 7.4 Reports (Weekly / Monthly)

- **Purpose:** shareable family activity digests.
- **Layout:** segmented "Weekly / Monthly"; period navigator row (‹ "May 12–18" ›).
  Card stack:
  1. **Family summary hero:** avatar group + headline stat "142 km together this
     week" (`display-sm` gradient text), 3 stat chips (Trips · Places · Alerts).
  2. **Distance by member:** horizontal bar chart, member avatars as axis labels.
  3. **Activity heatmap:** 7×24 grid card (intensity = `primary` alpha ramp),
     `body-sm` legend.
  4. **Top places:** ranked list tiles (place icon, visits count, total time).
  5. **Safety recap:** geofence events count, SOS count (hopefully 0 → success
     empty-mini-state "No emergencies 🎉"), battery-low incidents.
  6. Share button (app bar): exports a branded image card (Aurora header, key stats)
     via system share sheet.
- **States:** first week → partial-data banner "Collecting your first week…" with
  progress; loading skeleton per card; charts degrade to stat tiles on tiny screens.
- **A11y:** heatmap has row/column labels + summary sentence; share image includes
  alt text metadata.
