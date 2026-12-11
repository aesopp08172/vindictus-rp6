extends SceneTree
## Integration test: real nodes in a real scene tree, headless.
## Run: godot --headless --path . -s tests/test_integration.gd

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
	# Build a minimal scene tree manually.
	var root_node := Node3D.new()
	root.add_child(root_node)
	var settings := SettingsManager.new()
	var player := KarokPlayer.new()
	player.setup(KarokData.build(), settings)
	player.position = Vector3.ZERO
	root_node.add_child(player)
	_check(player.is_alive(), "player alive after setup")
	_check(is_equal_approx(player.hp, 320.0), "player HP 320 after setup")
	_check(player.data.get_attack("smash_4") != null, "player data loaded in node")
	# Enemy takes damage, hitstun, then dies.
	var enemy := EnemyBase.new()
	enemy.setup(KarokData.enemy_gnoll(), player, Color(0.3, 0.6, 0.3))
	enemy.position = Vector3(0, 0, -2)
	root_node.add_child(enemy)
	_check(enemy.is_alive(), "gnoll alive after setup")
	var killed: bool = enemy.take_damage(20.0, false, Vector3.ZERO)
	_check(not killed, "gnoll survives 20 damage (45 HP)")
	_check(is_equal_approx(enemy.hp, 25.0), "gnoll HP 25 after 20 damage")
	killed = enemy.take_damage(30.0, true, Vector3.ZERO)
	_check(killed, "gnoll dies from lethal damage")
	_check(not enemy.is_alive(), "gnoll not alive after death")
	# Boss: phases and part destruction.
	var boss := BossChieftain.new()
	boss.setup_boss(KarokData.boss_chieftain(), player)
	root_node.add_child(boss)
	_check(boss.phase == 1, "boss starts phase 1")
	_check(CombatSystem.boss_phase_for_hp(boss.hp, boss.data.max_hp) == 1, "boss phase fn agrees")
	boss.take_damage(150.0, false, Vector3.ZERO)
	_check(boss.helmet_broken, "boss helmet breaks after 150 damage")
	_check(boss.hp < 600.0, "boss HP reduced")
	# Player dodge i-frames block damage.
	player._try_dodge()
	_check(player._iframes > 0.0, "dodge grants i-frames")
	var took: bool = player.take_damage(50.0)
	_check(not took, "damage blocked during i-frames")
	_check(is_equal_approx(player.hp, 320.0), "player HP unchanged during i-frames")
	# Stamina: light attack costs stamina.
	var before: float = player.stamina
	player._try_light()
	_check(player.stamina < before, "light attack costs stamina")
	# Dungeon manager builds arena + wave 1.
	# NOTE: in a SceneTree -s test, _ready() does not fire synchronously on
	# add_child, so call it explicitly here (it is not re-run before quit).
	var dungeon := DungeonManager.new()
	root_node.add_child(dungeon)
	dungeon._ready()
	_check(dungeon.player != null, "dungeon spawns player")
	if dungeon.player != null:
		_check(dungeon.player.is_alive(), "dungeon player alive")
	# _ready() of spawned enemies is deferred in a -s test, so check the
	# dungeon's own list rather than the "enemies" group here.
	_check(dungeon._enemies.size() >= 2, "dungeon wave 1 spawns at least 2 enemies")
	print("----")
	print("checks: %d, failures: %d" % [_checks, _failures])
	quit(0 if _failures == 0 else 1)
