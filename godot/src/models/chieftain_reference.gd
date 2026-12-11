class_name ChieftainReference
extends RefCounted
## Reference data for the Gnoll Chieftain (赤怒酋長), adapted from the
## HTML/JS prototype's procedural model in `models.js` (`chieftain()`).
##
## REFERENCE ONLY — no prototype file was copied, and no GLB was imported.
## The prototype meshes are static and unrigged, so they cannot be used as
## animated Godot characters. This data exists so a future Godot procedural
## mesh builder can rebuild the Chieftain in the same proportions and
## colours, with a rig, instead of guessing.
##
## Prototype rig units: +x forward, +y weapon side, +z up, z=0 sole,
## z≈52.6 shoulder line, z≈66 crown, hammer tip ≈87.8.
## glTF export scale in the prototype: 1 rig unit = 0.03 m
## (so the Chieftain is ~2.6 m tall — a large Boss, as intended).
## Godot uses metres directly, so multiply rig units by SCALE below.

const SCALE := 0.03
## Chieftain height in rig units (hammer tip), for scale reference.
const HEIGHT_RIG_UNITS := 87.8
const SHOULDER_RIG_UNITS := 52.6

## Colour palette from prototype `models.js` (hex RGB).
const COLOURS := {
	"coat_red": 0xa44037,
	"shadow_fur": 0x752d28,
	"mane_red": 0xac372d,
	"fur_tips": 0xd05440,
	"mane_tips": 0xc74938,
	"fur": 0x9e4a34,
	"muzzle": 0xb17958,
	"fang": 0xf2dfb4,
	"eye": 0xffbe55,
	"iron_plate": 0x657076,
	"worn_edge": 0x9d9d90,
	"leather_band": 0x403634,
	"leather": 0x614539,
	"strap_edge": 0x705746,
	"steel": 0x9caaad,
	"iron": 0x53616a,
	"gold": 0xc7985d,
	"brass_buckle": 0xd2b283,
	"hammer_iron": 0x535b60,
	"hammer_haft": 0x6c4c35,
}

## Material values from prototype `tools/export-models.cjs`:
## metals metallic 0.68 / roughness 0.44; non-metals 0.0 / 0.82.
const METAL_METALLIC := 0.68
const METAL_ROUGHNESS := 0.44
const NONMETAL_METALLIC := 0.0
const NONMETAL_ROUGHNESS := 0.82

## Hammer (chieftainHammer): broad forged head, octagonal section,
## chamfered striking faces, saw-toothed outer spine, long haft.
## Head centre ≈ rig (41, 0, 0) in hammer-local space, head half-size
## ≈ 6.8 × 7.2 rig units; haft runs from ≈ -26 to +45 rig units.
const HAMMER_HEAD_HALF_SIZE_RIG := Vector3(6.8, 7.2, 12.4)
const HAMMER_HAFT_START_RIG := -26.0
const HAMMER_HAFT_END_RIG := 45.0

## Helmet: worn conical iron cap, forged rim, spear-point finial.
## Cap base ≈ rig z 72–74, tip ≈ z 80–88.
const HELMET_BASE_RIG_Z := 72.0
const HELMET_TIP_RIG_Z := 87.8

static func colour_hex(name: String) -> Color:
	if not COLOURS.has(name):
		return Color.WHITE
	var hex: int = COLOURS[name]
	return Color(float((hex >> 16) & 0xFF) / 255.0, float((hex >> 8) & 0xFF) / 255.0, float(hex & 0xFF) / 255.0)

static func rig_to_metres(rig_units: float) -> float:
	return rig_units * SCALE

static func height_metres() -> float:
	return HEIGHT_RIG_UNITS * SCALE
