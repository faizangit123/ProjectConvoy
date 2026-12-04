# Asset tracker

The 44 original GLBs imported in Godot and converted to editable Blender scenes. Expedition assets loaded from active preloads are marked below. An additional playable Mason GLB adds a prototype rig and one animation clip. Production UVs, textures, rigs, skinning and animations remain open for the character and enemy rosters.

| Family | Assets | Current use |
| --- | --- | --- |
| Crew | Mason, Elena, Rex, Nova, Blaze | All five preloaded. Mason uses the rigged playable GLB. His original static GLB supplies the geometry. |
| Infected | Walker, Runner, Bruiser, Spitter, Crawler, Screamer, Bomber, Stalker, Armored, Leaper, Spore Caster, Overlord | All twelve preloaded. Last Stand exercises Overlord. |
| Active vehicles | Pickup, Scout | Starter and escort in each expedition. |
| Planned vehicles | Advanced Rover, Armored Transport, Battle Truck, Command RV, Medical Van, Mobile Fortress, Repair Truck, Supply Truck | Static GLBs. Garage upgrades currently affect stats. |
| Settlement | Clinic, Farm, Garage, Housing, HQ, Power, Radio, Research, Storage, Watchtower, Workshop | Static GLBs. Watchtower marks the safehouse gate. Headquarters currently uses a menu. |
| Roadside props | Barrier, Concrete Wall, Container, Crate, Road, Supply Cache | Supply Cache, Barrier, Container and Crate are active. The road and other roadside scenery are generated in gameplay. |
| Audio | Pickup, Shot | Two original synthesized prototype cues loaded by the game. |
| Artwork | Interface, Mason, Roster, World | Four concept reference boards. Production portraits, icons and branding remain planned. |

The Blender conversion batch writes editable copies to a sibling directory. The tracked originals remain the GLBs. See [asset licenses](licenses/ASSET_LICENSES.md) for provenance and [third-party notices](licenses/THIRD_PARTY_NOTICES.md) for tooling.

All 44 GLBs use corrected linear glTF base-color factors derived from the original palette. Mason’s nonmetal surfaces use zero metallic response.

Mason’s editable rig is stored in `art_source/mason.blend`. The runtime asset is `assets/playable/mason.glb`. The signal clip uses rigidly weighted pieces, with 13 bones and one skinned mesh.

The Rally clip plays on activation. The combat HUD tracks the boost while it is active, then shows the remaining cooldown.
