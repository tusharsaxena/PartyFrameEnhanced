# Candidates: LibKa0s v1.141.0 -> v1.142.0

**Class A (delivered on the copy):** nothing visible. The four moved majors are not loaded by any
code path in this addon.

**Class B:** none for this addon today. The new settings belong to majors it does not consume:

- Callout minor 9 / CalloutSettings 8: `alpha`, `tagScale`, `fade` (CHANGELOG v1.142.0, *The
  call-out's opacity, tag line size and fade-out duration*).
- WaypointArrow minor 6 / WaypointArrowSettings 4: `alpha` (*The waypoint arrow's opacity*).
- Toast minor 6: `d.alpha`, `d.channel`, `SetAlpha` (*The toast's opacity and sound channel*).
- Feed 6 / FeedModel 10 / FeedInput 4: `layout.alpha` (*The feed's opacity*).

Each would arrive only with a whole-module adoption (class C), which this addon has no surface for.
Recorded as **deferred to the addon's next settings coverage pass** (`/dev-copilot:wow-settings-coverage`),
per the run's instruction; not offered, no issue filed.

**Class C:** Callout, Toast, Feed and WaypointArrow remain unadopted (no call-out, toast, feed or
waypoint surface in a party-frame addon). Nothing in this release changes that premise.
