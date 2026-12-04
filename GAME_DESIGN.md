# Game design

Project Convoy is an offline, portrait survival game for Android. The player steers a moving convoy through hostile roads, collects supplies, rescues survivors, and invests earned salvage in preparation for the next expedition.

## Implemented campaign

| Expedition | Distance | Progression |
| --- | ---: | --- |
| Road to Safehouse | 260 m | Available at the start. Victory unlocks Elena and Industrial Crossing. |
| Industrial Crossing | 340 m | Victory unlocks Last Stand. |
| Last Stand | 420 m | Extraction requires defeating the Overlord. Regular waves end when the boss arrives. Existing enemies remain active. |

Road to Safehouse starts with Walkers. Passing the checkpoint introduces Runners to the spawn pool. Passing the freight yard adds Bruisers for the approach to the watchtower.

Convoy fire tracks the nearest threat within range. Column follows the lead vehicle. Wedge moves the escort to the side, reduces direct attack damage and bypasses the Armored enemy’s resistance. Caches restore hull. Survivor rescues and combat contribute to salvage. Defeat banks earned salvage without unlocking an expedition. Abandoning banks none. The garage sells hull and firepower upgrades. Crew recruitment and the selected expedition persist locally.

| Survivor | Prototype ability |
| --- | --- |
| Mason | Rally increases fire rate. |
| Elena | Triage restores 25 hull. |
| Rex | Repair restores 40 hull. |
| Nova | Recon temporarily extends targeting range. |
| Blaze | Guard temporarily reduces incoming attack damage. |

The canonical infected roster follows the shipped filenames. Walker, Runner, Bruiser, Spitter, Crawler, Screamer, Bomber, Stalker, Armored, Leaper, Spore Caster, and Overlord. Several currently differ primarily by movement speed and health. Spitter and Spore Caster use ranged attacks, Screamer calls a Walker, Bomber can damage the convoy on defeat, and Overlord gates the final extraction.

## Planned

The next playable slice centers on Mason, the starter pickup, Road to Safehouse and Walker, Runner and Bruiser encounters. Priorities are readable silhouettes, one-handed controls, a clear objective, a readable combat HUD, and a satisfying finish. Inventory, equipment, modular vehicles, exploration, richer enemy behaviors, character progression, and the buildable headquarters follow the slice. The exploratory specifications live in [documentation/design_spec.md](documentation/design_spec.md).
