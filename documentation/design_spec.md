# Project Convoy — design specification v0.1

Status: approved style; all subsequent design choices provisional. Concept images may differ between iterations. The high-resolution character assets must be sculpted, retopologized, rigged and tested separately.

## Core loop
Drive expedition -> steer convoy -> auto-combat / formation choice -> collect salvage and rescue survivors -> return to settlement -> repair, research, upgrade -> unlock missions. First vertical slice uses a 260 m road with three enemy types. Target a 60–90 second first mission. No network, advertisements, premium currency or monetization initially.

## Visual direction
Mature stylized tactical 3D, softened but readable anatomy, strong silhouettes, chunky functional equipment, restrained surface wear, directional sunlight, subtle ambient color. Warm utility accents and muted military materials are exploratory, not mandatory. Avoid photorealism, gore, visual noise and excessive detail at gameplay distance. Vehicle fronts face -Z in Godot, Y up, approximately one unit per meter. Use shared material palettes and future atlases. Concept art is not geometry.

## Survivors
| Hero | Story and silhouette | Ability concept | Progression |
|---|---|---|---|
| Mason | Former disaster-response coordinator; broad shoulders, scarf, radio | Rally: temporary convoy fire-rate boost | Range, rally duration, leadership |
| Elena | Volunteer paramedic; compact build, rescue satchel, tied hair | Triage: recover ally health | Heal amount, rescue speed, protection |
| Rex | Former fleet mechanic; stocky, cap, tool case | Field repair: restore vehicle health | Repair efficiency, armor, salvage |
| Nova | Courier and surveyor; lean, hood or beanie, optical sensor | Recon: reveal threats and mark targets | Detection, critical support, movement |
| Blaze | Former industrial rescue worker; tall, broad, protective shield | Guard: temporary convoy damage reduction | Shield capacity, knockback, cooldown |

Shared animation plan: idle, walk, run, sprint, combat idle, attack, reload/recovery, hit, dodge, special, rescue, vehicle entry, win, defeat. Role-specific animations: radio gesture, kneeling triage, repair tool, scanning, shield brace. Use common skeleton naming where feasible but fit proportions independently. Starter model target 3–6k triangles, 512–1024 atlas; verify on target devices before scaling. All present GLBs are static blockouts only.

## Infected lineup (proposed)
| Enemy | Silhouette and cue | Behavior | Counter |
|---|---|---|---|
| Walker | Slumped torso, uneven arms | Slow swarm melee | Balanced fire |
| Runner | Lean forward silhouette | Fast flank | Scout mark |
| Spitter | Inflated throat and green patches | Ranged hazard after wind-up | Reposition |
| Crawler | Low, long posture | Surprise near debris | Recon |
| Bruiser | Wide shoulders, heavy hands | Slow heavy attack | Keep distance |
| Screamer | Raised neck crest | Calls reinforcements | Prioritize |
| Bomber | Rounded swollen torso | Telegraphs short burst on defeat | Distance |
| Stalker | Narrow hunched body, dark cloth | Ambush | Reveal |
| Armored | Thick chest plates | Resists frontal attacks | Flank |
| Leaper | Long arms, crouched pose | Jumps obstacles | Move on cue |
| Spore caster | Crown and shoulder growths | Area debuff | Interrupt |
| Overlord | Massive armored silhouette, red growths | Multi-phase boss | Rotate formations |

Animation plan: walk/locomotion, attack anticipation/impact/recovery, hit, defeat; unique telegraphs for jump, scream, spore, charge. Use non-gory dust, impact flashes and dissolve. Start with walker, runner, bruiser only; remaining roles are design plans, not implemented.

## Vehicle family
Pickup: starter general-purpose. Scout: fast recon. Armored transport: defense. Medical van: sustain. Supply truck: cargo. Battle truck: offensive support. Repair truck: maintenance. Command RV: team buffs. Advanced rover: difficult terrain. Mobile fortress: endgame defense. Upgrade progression: repaired chassis -> protective bumpers -> storage and role module -> advanced armor; all vehicle modules should have discrete attachment nodes. Current wheels are separate geometry but not rigged or pivot-corrected for animation. Column, wedge and future escort formation trade speed, coverage and protection; prototype toggles only positions.

## World & settlement
First region: roadside checkpoints, abandoned service stations, forest edges. Follow with flooded town, industrial yard, mountain pass and contaminated research district. Build modular road, barrier, wall, crate, container and cache. Settlement: HQ, garage, clinic, housing, workshop, storage, power, farm, watchtower, radio, research. Start with HQ, garage and clinic; upgrade visually by adding modules, not just numbers. Planned resources: salvage, fuel and supplies. No timers in initial offline build.

## UI flow
Start -> expedition select -> live mission -> reward -> settlement -> garage / crew / inventory -> next mission. Portrait HUD: mission objective and health top, gameplay center, thumb controls and formation bottom. Other screens: splash, onboarding, world map, character select and upgrade, vehicle customization, formation editor, resources, equipment, accessibility/settings, pause, victory/defeat, boss and notifications. Use Godot Control nodes and theme resources later; mockups are reference images. English and Hindi localization planned. UI must be tested at small screens.

## Branding, sound and effects
Project Convoy is a working title, not cleared for trademark. Name search and commercial release checks remain open. Logo concept: bold compact industrial wordmark with road/convoy motif, no imitation of existing logos. Original sound brief: engine loop, tire gravel, restrained creature vocals, impact ticks, repair chime, low-key music, mission stinger. No audio files included. VFX: muzzle flash, dust, sparks, smoke, status pulses, telegraph rings; begin with cheap mesh flash (present), then pooled particles.

## Production and performance
Use GLB transfer; Blender mesh cleanup, UV unwrap, texture bake, skeleton, skin weights and animation export before final import. Build collision shapes manually, use reusable materials, low-cost lighting, LOD when useful, pooled enemies and particles, then measure frame timing and thermal behavior on real Android. 30/60 FPS goals not guaranteed. Prototype uses Compatibility renderer and simple meshes, no benchmarking. Future stage: create art-quality Mason first, compare screenshots at actual portrait size, then productionize remaining assets.
