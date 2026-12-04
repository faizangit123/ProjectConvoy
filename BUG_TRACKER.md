# Bug tracker

| Area | Status | Detail |
| --- | --- | --- |
| Campaign saves | Fixed | Invalid field types recover individually. Truncated JSON falls back to defaults. Saves replace the prior file after a successful write. |
| Touch steering | Fixed in headless regression | Releasing a road drag over a GUI control clears the active drag. Pause and focus loss also clear input state. |
| Last Stand pacing | Fixed in campaign regression | Regular wave spawns stop when Overlord arrives. Previously the validation convoy was destroyed at extraction while fighting the boss and recurring waves. |
| Narrow portrait layout and touch ergonomics | Needs device validation | Check safe areas, control size, OS interruptions and touch drag on Android hardware. |
| Encounter and balance quality | Open | Several infected share their core movement and attack behavior. Device play-testing and balancing are still due. |
| Android export, licensing and performance | Open | Prepare an export build, review branding and asset rights, and measure performance and thermal behavior on representative hardware. |
