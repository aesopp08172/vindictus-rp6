extends SceneTree
## Headless combat tests. Run:
##   godot --headless --path . -s tests/test_combat.gd
## Exits 0 when all pass, 1 otherwise. No rendering, no RP6 needed.

var _failures: int = 0
var _checks: int = 0

func _check(cond: bool, label: String) -> void:
	_checks += 1
	if cond:
		print("PASS: ", label)
	else:
		_failures += 1
		printerr("FAIL: ", label)

func _init() -> void:
	# Smash chain: light count -> Smash id.
	_check(CombatSystem.smash_id_for_light_count(1) == "smash_1", "smash after 1 light = smash_1")
	_check(CombatSystem.smash_id_for_light_count(2) == "smash_2", "smash after 2 lights = smash_2")
	_check(CombatSystem.smash_id_for_light_count(3) == "smash_3", "smash after 3 lights = smash_3")
	_check(CombatSystem.smash_id_for_light_count(4) == "smash_4", "smash after 4 lights = smash_4")
	_check(CombatSystem.smash_id_for_light_count(9) == "smash_4", "smash clamps at smash_4")
	_check(CombatSystem.smash_id_for_light_count(0) == "smash_1", "smash clamps at smash_1")
	# Stamina.
	_check(CombatSystem.can_afford(10.0, 100.0), "can afford stamina cost")
	_check(not CombatSystem.can_afford(10.0, 5.0), "cannot afford stamina cost")
	_check(is_equal_approx(CombatSystem.stamina_after(20.0, 50.0), 30.0), "stamina after cost")
	_check(is_equal_approx(CombatSystem.stamina_after(20.0, 5.0), 0.0), "stamina never below 0")
	# Arc / range.
	_check(CombatSystem.is_in_arc(Vector3.FORWARD, Vector3.ZERO, Vector3(0, 0, -2), 3.0, 90.0), "target in front in arc")
	_check(not CombatSystem.is_in_arc(Vector3.FORWARD, Vector3.ZERO, Vector3(0, 0, 2), 3.0, 90.0), "target behind not in arc")
	_check(not CombatSystem.is_in_arc(Vector3.FORWARD, Vector3.ZERO, Vector3(0, 0, -5), 3.0, 90.0), "target out of range")
	# Directional damage.
	_check(is_equal_approx(CombatSystem.damage_with_direction(10.0, Vector3.FORWARD, Vector3.ZERO, Vector3(0, 0, -2)), 10.0), "front hit full damage")
	_check(is_equal_approx(CombatSystem.damage_with_direction(10.0, Vector3.FORWARD, Vector3.ZERO, Vector3(0, 0, 2)), 5.0), "behind hit half damage")
	# Boss phases.
	_check(CombatSystem.boss_phase_for_hp(600.0, 600.0) == 1, "boss phase 1 at full HP")
	_check(CombatSystem.boss_phase_for_hp(300.0, 600.0) == 2, "boss phase 2 at 50% HP")
	_check(CombatSystem.boss_phase_for_hp(100.0, 600.0) == 3, "boss phase 3 at low HP")
	# Karok data.
	var karok: CharacterData = KarokData.build()
	_check(karok.id == "karok", "karok id")
	_check(karok.get_attack("smash_4") != null, "karok has smash_4")
	_check(karok.get_attack("grab") != null and karok.get_attack("grab").is_grab, "karok grab exists")
	_check(karok.get_attack("sp_burst") != null and karok.get_attack("sp_burst").is_sp, "karok SP exists")
	_check(karok.get_attack("light_1") != null, "karok light_1 exists")
	_check(karok.max_hp == 320.0, "karok max HP 320")
	# Enemies / boss data.
	_check(KarokData.enemy_gnoll().max_hp == 45.0, "gnoll HP 45")
	_check(KarokData.enemy_gnoll_archer().max_hp == 32.0, "gnoll archer HP 32")
	_check(KarokData.enemy_gnoll_brute().max_hp == 90.0, "gnoll brute HP 90")
	var boss: CharacterData = KarokData.boss_chieftain()
	_check(boss.max_hp == 600.0, "boss HP 600")
	_check(boss.get_attack("spin") != null, "boss spin attack exists")
	_check(boss.get_attack("slam") != null, "boss slam attack exists")
	_check(boss.get_attack("charge") != null, "boss charge attack exists")
	_check(boss.get_attack("enrage_combo") != null, "boss enrage combo exists")
	# Prototype-reuse (2026-12-11 audit): Boss timings adapted from
	# combat.js sweep/slam; buffer window 0.20 s from the prototype.
	_check(is_equal_approx(boss.get_attack("spin").windup, 0.77), "boss spin windup 0.77 (prototype sweep)")
	_check(is_equal_approx(boss.get_attack("spin").arc_degrees, 360.0), "boss spin arc 360 (prototype decisive sweep)")
	_check(is_equal_approx(boss.get_attack("slam").windup, 1.00), "boss slam windup 1.00 (prototype slam)")
	_check(is_equal_approx(boss.get_attack("slam").recovery, 1.09), "boss slam recovery 1.09 (prototype slam)")
	# Chieftain reference data (prototype models.js palette/proportions).
	_check(is_equal_approx(ChieftainReference.height_metres(), 87.8 * 0.03), "chieftain reference height ~2.63 m")
	_check(ChieftainReference.COLOURS["coat_red"] == 0xa44037, "chieftain coat red matches prototype")
	# Save round-trip (in-memory only; file path is user://).
	var data: Dictionary = SaveManager.default_data()
	data = SaveManager.record_clear(data, 123.4, "巨柱・北方廢墟")
	_check(int(data["dungeon_clears"]) == 1, "save records 1 clear")
	_check(int(data["boss_kills"]) == 1, "save records 1 boss kill")
	_check("巨柱・北方廢墟" in data["equipment"], "save records drop")
	_check(is_equal_approx(float(data["best_clear_time_sec"]), 123.4), "save records best time")
	# Hitstop.
	var atk: AttackData = karok.get_attack("smash_4")
	_check(CombatSystem.hitstop_seconds(atk, false) > 0.0, "hitstop > 0")
	_check(CombatSystem.hitstop_seconds(atk, true) > CombatSystem.hitstop_seconds(atk, false), "kill hitstop longer than normal")

	print("----")
	print("checks: %d, failures: %d" % [_checks, _failures])
	quit(0 if _failures == 0 else 1)
