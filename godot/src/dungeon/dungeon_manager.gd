class_name DungeonManager
extends Node3D
## Northern Ruins / 北方廢墟 — dungeon-only vertical slice.
## Wave 1: 2 Gnolls. Wave 2: 1 Gnoll Archer + 1 Brute. Wave 3: Boss.
## Boss gate closes until the wave is cleared. Victory -> equipment drop
## (simple table) + local save. No town, no quest hub in this slice.

signal victory(clear_time_sec: float, drop_name: String)
signal defeat

const DROP_TABLE: Array[String] = ["巨柱・北方廢墟", "卡魯護手・廢墟", "體力藥水 x3"]

var settings: SettingsManager
var player: KarokPlayer
var _enemies: Array[EnemyBase] = []
var _wave: int = 0
var _start_time: float = 0.0
var _cleared: bool = false
var _save_data: Dictionary = {}
var _hud: CanvasLayer

func _ready() -> void:
	settings = SettingsManager.new()
	settings.load()
	settings.apply_to_project()
	_save_data = SaveManager.load_data()
	_build_arena()
	_build_player()
	_build_hud()
	_start_time = Time.get_ticks_msec() / 1000.0
	_start_wave(1)

func _build_arena() -> void:
	# Stone floor, ruined walls, pillars — all procedural placeholder meshes.
	var floor := MeshInstance3D.new()
	var floor_mesh := BoxMesh.new()
	floor_mesh.size = Vector3(36, 0.5, 36)
	floor.mesh = floor_mesh
	floor.position.y = -0.25
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.35, 0.33, 0.3)
	floor.material_override = fmat
	add_child(floor)
	var static_body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(36, 0.5, 36)
	col.shape = box
	col.position.y = -0.25
	static_body.add_child(col)
	add_child(static_body)
	# Perimeter walls (4).
	for i in 4:
		var wall := MeshInstance3D.new()
		var wmesh := BoxMesh.new()
		wmesh.size = Vector3(36, 4, 1)
		wall.mesh = wmesh
		var wmat := StandardMaterial3D.new()
		wmat.albedo_color = Color(0.45, 0.42, 0.38)
		wall.material_override = wmat
		match i:
			0:
				wall.position = Vector3(0, 2, -18)
			1:
				wall.position = Vector3(0, 2, 18)
			2:
				wall.position = Vector3(-18, 2, 0)
				wall.rotation.y = PI / 2
			3:
				wall.position = Vector3(18, 2, 0)
				wall.rotation.y = PI / 2
		add_child(wall)
	# Ruined pillars.
	for pos in [Vector3(-10, 0, -10), Vector3(10, 0, -10), Vector3(-10, 0, 10), Vector3(10, 0, 10)]:
		var pillar := MeshInstance3D.new()
		var pmesh := CylinderMesh.new()
		pmesh.top_radius = 0.6
		pmesh.bottom_radius = 0.8
		pmesh.height = 5.0
		pillar.mesh = pmesh
		pillar.position = pos + Vector3(0, 2.5, 0)
		var pmat := StandardMaterial3D.new()
		pmat.albedo_color = Color(0.5, 0.48, 0.44)
		pillar.material_override = pmat
		add_child(pillar)
	# Lighting: one directional sun + ambient via WorldEnvironment.
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.05, 0.05, 0.08)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.4, 0.42, 0.5)
	environment.ambient_light_energy = 0.8
	env.environment = environment
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -30, 0)
	sun.shadow_enabled = true
	add_child(sun)

func _build_player() -> void:
	player = KarokPlayer.new()
	player.setup(KarokData.build(), settings)
	player.position = Vector3(0, 0, 12)
	add_child(player)
	player.died.connect(_on_player_died)
	player.hp_changed.connect(_on_player_hp_changed)

func _build_hud() -> void:
	_hud = DungeonHUD.new()
	_hud.setup(player, settings)
	add_child(_hud)

func _spawn_enemy(enemy_data: CharacterData, pos: Vector3, color: Color) -> EnemyBase:
	var e := EnemyBase.new()
	e.setup(enemy_data, player, color)
	e.position = pos
	add_child(e)
	_enemies.append(e)
	e.died.connect(_on_enemy_died)
	return e

func _spawn_boss(pos: Vector3) -> BossChieftain:
	var b := BossChieftain.new()
	b.setup_boss(KarokData.boss_chieftain(), player)
	b.position = pos
	add_child(b)
	_enemies.append(b)
	b.died.connect(_on_enemy_died)
	b.part_destroyed.connect(_on_part_destroyed)
	b.phase_changed.connect(_on_phase_changed)
	return b

func _start_wave(wave: int) -> void:
	_wave = wave
	match wave:
		1:
			_spawn_enemy(KarokData.enemy_gnoll(), Vector3(-6, 0, -6), Color(0.3, 0.6, 0.3))
			_spawn_enemy(KarokData.enemy_gnoll(), Vector3(6, 0, -6), Color(0.3, 0.6, 0.3))
			_hud.show_message("北方廢墟 — 第一波：豺狼人")
		2:
			_spawn_enemy(KarokData.enemy_gnoll_archer(), Vector3(-8, 0, -10), Color(0.4, 0.5, 0.7))
			_spawn_enemy(KarokData.enemy_gnoll_brute(), Vector3(8, 0, -8), Color(0.6, 0.4, 0.25))
			_hud.show_message("第二波：豺狼射手、豺狼壯漢")
		3:
			_spawn_boss(Vector3(0, 0, -12))
			_hud.show_message("Boss：赤怒酋長")

func _on_enemy_died(enemy: EnemyBase) -> void:
	_enemies.erase(enemy)
	player.sp = minf(player.data.max_sp, player.sp + 15.0)
	player.sp_changed.emit(player.sp, player.data.max_sp)
	if _enemies.is_empty() and not _cleared:
		if _wave < 3:
			_start_wave(_wave + 1)
		else:
			_on_victory()

func _on_victory() -> void:
	_cleared = true
	var clear_time: float = Time.get_ticks_msec() / 1000.0 - _start_time
	var drop: String = DROP_TABLE[randi() % DROP_TABLE.size()]
	_save_data = SaveManager.record_clear(_save_data, clear_time, drop)
	SaveManager.save_data(_save_data)
	_hud.show_message("通關！掉落：%s（已存檔）" % drop)
	victory.emit(clear_time, drop)

func _on_player_died() -> void:
	_save_data["deaths"] = int(_save_data.get("deaths", 0)) + 1
	SaveManager.save_data(_save_data)
	_hud.show_message("你倒下了… 按 A / 互動鍵重新開始")
	defeat.emit()

func _on_player_hp_changed(hp: float, max_hp: float) -> void:
	_hud.update_hp(hp, max_hp)

func _on_part_destroyed(part_name: String) -> void:
	_hud.show_message("部位破壞：%s！Boss 受擊傷害 +25%%" % part_name)

func _on_phase_changed(phase: int) -> void:
	_hud.show_message("Boss 進入階段 %d" % phase)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause_game"):
		get_tree().paused = not get_tree().paused
		_hud.show_message("已暫停" if get_tree().paused else "繼續")
	if event.is_action_pressed("interact") and not player.is_alive():
		get_tree().reload_current_scene()
