# Reuse audit — HTML/JS prototype (`aesopp08172/-apk`) → Godot Karok

Audited 2026-12-11, before pushing the Godot project into `aesopp08172/-apk`
under `godot/`. The prototype is Fiona sword/shield, 2D arena, HTML/JS +
WebView APK. The Godot slice is Karok pillar, 3D, dungeon-only. Reuse is
**adaptation, not copy-paste**: numbers are re-scaled to the Godot HP/stamina
scale (Karok 320 HP / Boss 600 HP, vs prototype Fiona 100 HP / Boss 410 HP),
and no prototype file was copied into this project.

## Reusable — adapted into this Godot project

| Prototype source | What was reused | How it landed in Godot |
|---|---|---|
| `combat.js` — Boss sweep | Sweep windup 0.77 / swing 0.17 / recover 0.77; decisive-battle sweep arc = full 360° | `karok_data.gd` Boss `spin`: windup 0.77, active 0.17, recovery 0.77, arc 360° (was 0.60 / 0.25 / 0.70) |
| `combat.js` — Boss slam | Slam windup 1.00 / swing 0.16 / recover 1.09, damage 31 | `karok_data.gd` Boss `slam`: windup 1.00, active 0.16, recovery 1.09 (was 0.75 / 0.15 / 0.80); damage kept at Godot scale (32) |
| `combat.js` — Boss AI | chase → windup → swing → recover, alternating sweep / slam | Already the same state machine in `src/enemies/enemy.gd` + `src/boss/boss_chieftain.gd` (phase-gated: spin in phase 1, slam/charge in phase 2, enrage combo in phase 3) |
| `combat.js` — dodge | Dodge cost 23 stamina, i-frames t 0.015–0.29 (0.275 s window), dodge duration 0.39 | Godot dodge i-frames 0.28 s (`karok_data.gd`, `karok_player.gd`) — already aligned; cost kept at 18 for Karok's heavier feel, noted here |
| `combat.js` — input buffer | Buffered action window 0.20 s; fixed-step 1/120, hitstop freeze | `karok_player.gd` buffer window changed 0.25 → **0.20 s** to match the prototype |
| `combat.js` — hitstop | Light 0.030, heavy 0.054, block 0.035, player-hit 0.05; kill hitstop longer | Already the same shape in `CombatSystem.hitstop_seconds()` (kill ×1.8); Godot values 0.05–0.14 by attack, kept |
| `combat.js` — Smash chain | Light x1/x2/x3 → finisher 1/2/3 with rising damage (18/24/37), duration (0.60/0.47/0.79) and cost (10/12/18); longer finishers = longer commitment | Already the same rule in `CombatSystem.smash_id_for_light_count()`; Godot extends it to a 4th Smash (Karok pillar, 78 dmg) |
| `combat.js` — stamina | Regen 22/s (7/s while guarding), regen delay 0.48 s after spending | Godot regen 20/s (`karok_data.gd`), delay-equivalent via regen only when idle — close, kept |
| `combat.js` — arena | Bounds ~796 × 396 units (2D), player/boss separation radius 39 | Godot arena is 36 × 36 m with 4 ruined pillars (`dungeon_manager.gd`); separation is handled by physics, not a hard 2D radius |
| `index.html` — controls | Keyboard J light / K heavy / Space dodge / L guard / Q lock; gamepad West light, North heavy, South dodge, LB guard, R3 lock, Start pause; touch pads + virtual stick | Godot RP6 map keeps the same keys where they fit Karok: J/K/Space/Q, gamepad Y light / X Smash / B dodge / R3 switch lock-on / Start pause. **L/LB guard is deliberately NOT ported** — Karok has no shield; L1 is grab |
| `index.html` / `combat.js` — save | `localStorage` keys `perilous-ruins-decisive-v1`, record `{wins, best}` (best clear time) | Same shape in `SaveManager` (`user://save.json`: `dungeon_clears`, `boss_kills`, `best_clear_time_sec`, `equipment`, `deaths`) |
| `models.js` — Chieftain reference | Red-fur coat, iron conical helmet + finial, forged hammer; colour palette and rig proportions (see `src/models/chieftain_reference.gd`) | Reference data only, as GDScript constants for the future procedural mesh builder. **No GLB was copied.** |
| `models.js` + `tools/export-models.cjs` — mesh pipeline | Faceted jointed meshes (`joint`/`rings`/`loft`/`rod`/`spike`/`panel`); per-face colours; glTF axis conversion `[-y, z, x]`, scale 0.03 m per rig unit; one node per joint, gear as child of its arm | Design reference for a future Godot procedural-mesh builder (same joint/ring/loft vocabulary, same 0.03 scale). The JS code itself was **not** ported — Godot uses `CapsuleMesh`/`BoxMesh`/`CylinderMesh` placeholders for now |
| `models.js` — material values | Metals metallic 0.68 / roughness 0.44; non-metals metallic 0 / roughness 0.82 | Recorded in `src/models/chieftain_reference.gd` for the future mesh builder |
| `tests/combat.cjs` — test ideas | Idle player loses; a hit at range finishes a wounded boss; finisher 2 > finisher 1 in damage and duration; guard blocks at stamina cost | Already covered by Godot `tests/test_combat.gd` (38 checks) and `tests/test_integration.gd` (19 checks) in Godot terms; guard tests are Fiona-only and were **not** ported |

## NOT reusable — do not port

| Prototype item | Why not |
|---|---|
| `index.html`, `audio.js`, 2D canvas renderer, `GameActivity.java`, `android/build.sh` | HTML/JS + WebView-specific. Godot has its own renderer, audio and Android export. The WebView build script is irrelevant to Godot. |
| Fiona sword/shield combat (`guard`, perfect guard, counter, `guardCost` 18/34, counter dmg 32) | Fiona-only. Karok has no shield; porting it would contradict the confirmed Karok-first scope. |
| `assets/models/*.glb` (Fiona 3,120 tris, reference Fiona 14,109 tris, Chieftain 5,244 tris, equipment GLBs) | Static, **unrigged** meshes — no skeleton, no animation. They cannot be dropped into Godot as animated characters. The Chieftain GLB is a reference for proportions/colours only; a Godot Karok/Chieftain must be built as a new procedural/rigged model. |
| Karok model / geometry | **Does not exist in the prototype.** No Karok mesh, no pillar weapon, no grab animation. Karok must be built from scratch (procedural, reference-based). |
| Nexon original assets | None are in the prototype (all models are procedural/self-made), and none may be introduced. Do not extract or use Nexon models, textures, music or code. |
| `tools/extract-workshop.py`, `tools/workshop-sources.json` | Workshop-source extraction tooling for the old prototype; not applicable to the Godot build and not a source of game assets. |

## Scaling note

Prototype numbers are in a 2D arena where 1 unit ≈ 0.03 m and the player
has 100 HP. Godot is 3D metres with Karok at 320 HP and the Boss at 600 HP.
Damage/range/timing were therefore adapted, not copied 1:1: timings and arcs
(windup, swing, recovery, 360° sweep) transfer directly; damage and range
were re-scaled to the Godot HP scale and to 3D metres (e.g. Boss sweep range
112 prototype units ≈ 3.36 m → Godot spin range 3.6 m).
