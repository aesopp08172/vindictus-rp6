# TEST_REPORT.md — Vindictus Karok v0.1.1

Date: 2026-12-11. Engine: Godot 4.4.1.stable.official.49a5bc7b6
(linux.x86_64, downloaded from github.com/godotengine/godot/releases,
verified with `--version`). No RP6 hardware in this environment.

## v0.1.1 re-test (prototype reuse, 2026-12-11)

| Test | Command | Result |
|---|---|---|
| Project import | `godot --headless --path . --import` | Clean, exit 0, `ChieftainReference` registered |
| Combat unit tests | `godot --headless --path . -s tests/test_combat.gd` | **44 checks, 0 failures** (was 38; +6 new: Boss spin/slam timings, 360° arc, Chieftain reference height/colour) |
| Integration tests | `godot --headless --path . -s tests/test_integration.gd` | **19 checks, 0 failures** |

Changes verified in this run: Boss `spin` windup 0.77 / active 0.17 /
recovery 0.77, `slam` windup 1.00 / active 0.16 / recovery 1.09,
input buffer 0.20 s. No other numbers changed.

## v0.1.0

## Passed

| Test | Command | Result |
|---|---|---|
| Project import | `godot --headless --path . --import` | Clean, no script errors (after fixing `Input.get_joypad_axis`) |
| Script checks | `--check-only --script` for every `.gd` in `src/` and `tests/` | All pass, no errors |
| Combat unit tests | `godot --headless --path . -s tests/test_combat.gd` | **38 checks, 0 failures** — Smash chain 1–4 + clamping, stamina afford/spend/floor, arc/range, directional damage (front 100% / behind 50%), Boss phases 1/2/3, Karok + 3 enemies + Boss data, save record-clear, hitstop (kill > normal) |
| Integration tests | `godot --headless --path . -s tests/test_integration.gd` | **19 checks, 0 failures** — real nodes in a scene tree: player setup HP 320, gnoll damage/death, Boss phase 1 + helmet break at 150 damage, dodge i-frames block damage, light attack costs stamina, dungeon spawns player + wave 1 (2 enemies) |
| Main scene run | `godot --headless --path . --quit-after 300 main.tscn` | Ran 300 frames, exit 0, no errors |

## Fixed during testing

1. `Input.get_joypad_axis()` is not a static function in Godot 4.4 —
   replaced with `Input.get_vector()` + dedicated `camera_left/right/up/down`
   actions (right stick, axis 2/3) in `project.godot`.
2. Integration test: `_ready()` does not fire synchronously on `add_child`
   in a SceneTree `-s` test — test now calls `dungeon._ready()` explicitly
   and checks `dungeon._enemies` instead of the deferred `enemies` group.
   This is a test-harness artefact, not a game bug (in the real game
   `_ready()` runs on the next frame).

## NOT tested / untested

- **RP6 on-device testing: NOT tested.** No Retroid Pocket 6 hardware here.
  Do not claim the game runs at 60 FPS, or that the physical controls work,
  on RP6 until it is installed and played there.
- **Physical gamepad testing: NOT tested.** No gamepad in this environment.
  Input map follows the RP6 layout in the task, but no button was pressed
  on real hardware. Keyboard fallback (WASD/J/K/Space) is the only input
  exercised, and only indirectly (headless run has no input).
- **Visual / rendering check: NOT tested.** Headless run has no GPU output.
  Placeholder models are procedural (capsule/box/cylinder) and have never
  been seen on screen. Camera, lighting and HUD layout are unverified visually.
- **Audio: NOT implemented, NOT tested.**
- **Training area, character/equipment menu (Select), D-pad items,
  lock-on switching (R3): NOT implemented** — see `ROADMAP.md`.

## Android APK export — BLOCKED in this environment

No APK was produced. Exact blockers, in order:

1. **No Godot installed initially** — fixed by downloading Godot 4.4.1
   (60 MB, `~/workspace/tools/godot-4.4.1/`).
2. **No export templates, no JDK, no Android SDK** in this VM
   (`java` not found, no `~/Android`, no templates).
3. **Export templates download (1,150 MB) throttled in this VM.**
   Started 2026-12-11 ~05:36 HKT from
   `github.com/godotengine/godot/releases/download/4.4.1-stable/Godot_v4.4.1-stable_export_templates.tpz`.
   It reached ~1,005 MB (~87%) and then advanced only ~1–2 s of curl
   progress per 2 minutes of wall time (current speed ~2.4 MB/s, falling).
   At that rate completion would take hours. The partial download was
   stopped and deleted; it can be resumed later with `curl -C -`.
4. **Even with templates, a Gradle Android build would still need**
   JDK 17 + Android SDK (Command Line Tools, Platform 34, Build Tools
   34.0.0) + a signing keystore, none of which are installed here.
   This VM also had only ~321–409 MB free RAM (7.8 GB total, 7.4 GB used)
   at test time, so a Gradle build is likely to run out of memory here.
5. **No signing key exists yet.** A release keystore must be created once
   and kept — losing it means the APK cannot be updated over an existing
   install while keeping save data.

### Exact steps to export on a machine with Android SDK / templates

```sh
# 1. Godot 4.4.1 + export templates (Editor > Manage Export Templates,
#    or unzip Godot_v4.4.1-stable_export_templates.tpz into
#    ~/.local/share/godot/export_templates/4.4.1.stable/)
# 2. JDK 17 + Android SDK, set ANDROID_HOME, install:
#    sdkmanager "platform-tools" "platforms;android-34" "build-tools;34.0.0"
# 3. In Godot: Project > Export > Android, set a keystore (release),
#    or create one with: keytool -genkey -v -keystore karok-release.keystore
#    -alias karok -keyalg RSA -keysize 2048 -validity 10000
# 4. Export:
godot --headless --path . --export-release Android ../vindictus-karok.apk
# 5. Install on RP6 (allow unknown sources), playtest, record FPS / heat.
```

`export_presets.cfg` in this project is already written for Android
ARM64-v8a only, package `hk.vindictus.karok`, version 0.1.0, immersive mode.
