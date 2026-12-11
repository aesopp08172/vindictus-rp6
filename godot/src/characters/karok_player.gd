class_name KarokPlayer
extends CharacterBody3D
## Karok player controller. Third-person, gamepad-first, keyboard fallback.
## Third-person camera: SpringArm3D + right stick / mouse.
## Combat: light chain -> Smash, grab (L1), SP burst (R1), dodge i-frames,
## stamina, input buffering, hitstop. NO shield block — Karok has none.
##
## PLACEHOLDER ART: capsule + box pillar, built in code. Not final art.
## 佔位模型：程式生成膠囊 + 方柱，唔係最終美術。

signal hp_changed(hp: float, max_hp: float)
signal stamina_changed(value: float, max_value: float)
signal sp_changed(value: float, max_value: float)
signal died

const GRAVITY := 20.0

var data: CharacterData
var hp: float = 320.0
var stamina: float = 100.0
var sp: float = 50.0
var light_count: int = 0
var lock_target: Node3D = null

var _attack: AttackData = null
var _attack_timer: float = 0.0
var _attack_phase: String = "" # "", "windup", "active", "recovery"
var _attack_hit_done: bool = false
var _buffered_action: String = ""
var _buffer_timer: float = 0.0
var _hitstop_timer: float = 0.0
var _dodge_timer: float = 0.0
var _dodge_dir: Vector3 = Vector3.ZERO
var _iframes: float = 0.0
var _grab_cooldown: float = 0.0
var _sp_cooldown: float = 0.0
var _yaw: float = 0.0
var _pitch: float = -0.35
var _camera: Camera3D
var _spring: SpringArm3D
var _body_mesh: MeshInstance3D
var _pillar_mesh: MeshInstance3D
var _settings: SettingsManager
var _dead: bool = false

func setup(p_data: CharacterData, settings: SettingsManager) -> void:
	data = p_data
	_settings = settings
	hp = data.max_hp
	stamina = data.max_stamina
	sp = 50.0

func _ready() -> void:
	_build_placeholder()
	_build_camera()

func _build_placeholder() -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.55
	cap.height = 1.9
	col.shape = cap
	col.position.y = 0.95
	add_child(col)
	_body_mesh = MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.55
	body_mesh.height = 1.9
	_body_mesh.mesh = body_mesh
	_body_mesh.position.y = 0.95
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.55, 0.35, 0.2)
	_body_mesh.material_override = mat
	add_child(_body_mesh)
	# Pillar weapon held to the side.
	_pillar_mesh = MeshInstance3D.new()
	var pillar := BoxMesh.new()
	pillar.size = Vector3(0.35, 0.35, 2.2)
	_pillar_mesh.mesh = pillar
	_pillar_mesh.position = Vector3(0.7, 1.1, 0.2)
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.4, 0.4, 0.45)
	_pillar_mesh.material_override = pmat
	add_child(_pillar_mesh)

func _build_camera() -> void:
	_spring = SpringArm3D.new()
	_spring.spring_length = 5.0
	_spring.position.y = 1.8
	add_child(_spring)
	_camera = Camera3D.new()
	_camera.fov = 65.0
	_spring.add_child(_camera)

func _physics_process(delta: float) -> void:
	if _dead:
		return
	_grab_cooldown = maxf(0.0, _grab_cooldown - delta)
	_sp_cooldown = maxf(0.0, _sp_cooldown - delta)
	_iframes = maxf(0.0, _iframes - delta)
	_buffer_timer = maxf(0.0, _buffer_timer - delta)
	if _buffer_timer <= 0.0:
		_buffered_action = ""
	if _hitstop_timer > 0.0:
		_hitstop_timer -= delta
		return
	_regen_stamina(delta)
	_update_camera(delta)
	if _dodge_timer > 0.0:
		_dodge_timer -= delta
		velocity.x = _dodge_dir.x * data.run_speed * 1.8
		velocity.z = _dodge_dir.z * data.run_speed * 1.8
	elif _attack_phase != "":
		_update_attack(delta)
	else:
		_update_move(delta)
		_update_combat_input()
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.5
	move_and_slide()

func _regen_stamina(delta: float) -> void:
	if _attack_phase == "" and _dodge_timer <= 0.0:
		stamina = minf(data.max_stamina, stamina + data.stamina_regen * delta)
		stamina_changed.emit(stamina, data.max_stamina)

func _update_camera(delta: float) -> void:
	var sens: float = 2.2
	if _settings != null:
		sens = 2.2 * _settings.camera_sensitivity
	var cam: Vector2 = Input.get_vector("camera_left", "camera_right", "camera_up", "camera_down")
	var dz: float = 0.2
	if _settings != null:
		dz = _settings.stick_deadzone
	if absf(cam.x) > dz:
		_yaw -= cam.x * sens * delta
	if absf(cam.y) > dz:
		_pitch = clampf(_pitch - cam.y * sens * delta, -1.0, 0.6)
	rotation.y = _yaw
	_spring.rotation.x = _pitch
	if Input.is_action_just_pressed("reset_camera") and lock_target != null:
		_face_target(lock_target)

func _move_input() -> Vector2:
	var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	return v

func _update_move(delta: float) -> void:
	var input_vec: Vector2 = _move_input()
	var running: bool = Input.is_action_pressed("run")
	var speed: float = data.run_speed if running else data.walk_speed
	if running and input_vec.length() > 0.1:
		stamina = maxf(0.0, stamina - 6.0 * delta)
	var dir: Vector3 = (transform.basis * Vector3(input_vec.x, 0.0, input_vec.y))
	dir.y = 0.0
	dir = dir.normalized() if dir.length() > 0.001 else Vector3.ZERO
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	if dir.length() > 0.1:
		var target_yaw: float = atan2(dir.x, dir.z)
		# Face movement direction (visual body yaw is the node yaw here).
		_yaw = lerp_angle(_yaw, target_yaw, 10.0 * delta)

func _update_combat_input() -> void:
	if Input.is_action_just_pressed("light_attack"):
		_try_light()
	elif Input.is_action_just_pressed("smash_attack"):
		_try_smash()
	elif Input.is_action_just_pressed("grab_special"):
		_try_grab()
	elif Input.is_action_just_pressed("sp_skill"):
		_try_sp()
	elif Input.is_action_just_pressed("dodge"):
		_try_dodge()
	elif Input.is_action_just_pressed("lock_on"):
		# Lock-on target is assigned by the dungeon (nearest enemy).
		pass
	# Buffering: an attack pressed during recovery queues the next action.
	# Buffer window 0.20 s, matching the HTML/JS prototype (combat.js).
	if _attack_phase == "recovery":
		if Input.is_action_just_pressed("light_attack"):
			_buffered_action = "light"
			_buffer_timer = 0.20
		elif Input.is_action_just_pressed("smash_attack"):
			_buffered_action = "smash"
			_buffer_timer = 0.20

func _start_attack(attack: AttackData) -> void:
	if attack == null:
		return
	if not CombatSystem.can_afford(attack.stamina_cost, stamina):
		return
	if attack.is_sp and sp < attack.sp_cost:
		return
	stamina = CombatSystem.stamina_after(attack.stamina_cost, stamina)
	if attack.is_sp:
		sp -= attack.sp_cost
		sp_changed.emit(sp, data.max_sp)
	_attack = attack
	_attack_timer = 0.0
	_attack_phase = "windup"
	_attack_hit_done = false
	velocity.x = 0.0
	velocity.z = 0.0

func _try_light() -> void:
	var id: String = "light_%d" % (clampi(light_count, 0, 3) + 1)
	var attack: AttackData = data.get_attack(id)
	_start_attack(attack)
	if _attack_phase != "":
		light_count = mini(light_count + 1, 4)

func _try_smash() -> void:
	var smash_id: String = CombatSystem.smash_id_for_light_count(maxi(light_count, 1))
	var attack: AttackData = data.get_attack(smash_id)
	_start_attack(attack)
	if _attack_phase != "":
		light_count = 0

func _try_grab() -> void:
	if _grab_cooldown > 0.0:
		return
	var attack: AttackData = data.get_attack("grab")
	_start_attack(attack)
	if _attack_phase != "":
		_grab_cooldown = attack.cooldown

func _try_sp() -> void:
	if _sp_cooldown > 0.0:
		return
	var attack: AttackData = data.get_attack("sp_burst")
	if attack == null or sp < attack.sp_cost:
		return
	_start_attack(attack)
	if _attack_phase != "":
		_sp_cooldown = attack.cooldown

func _try_dodge() -> void:
	if not CombatSystem.can_afford(data.dodge_cost, stamina):
		return
	stamina = CombatSystem.stamina_after(data.dodge_cost, stamina)
	var input_vec: Vector2 = _move_input()
	var dir: Vector3 = (transform.basis * Vector3(input_vec.x, 0.0, input_vec.y))
	if dir.length() < 0.1:
		dir = -transform.basis.z
	dir.y = 0.0
	_dodge_dir = dir.normalized()
	_dodge_timer = 0.32
	_iframes = data.dodge_iframes
	_attack_phase = ""
	_attack = null

func _update_attack(delta: float) -> void:
	if _attack == null:
		_attack_phase = ""
		return
	_attack_timer += delta
	if _attack_phase == "windup" and _attack_timer >= _attack.windup:
		_attack_phase = "active"
		_attack_timer = 0.0
	elif _attack_phase == "active":
		if not _attack_hit_done:
			_attack_hit_done = true
			_apply_attack_hit()
		if _attack_timer >= _attack.active_time:
			_attack_phase = "recovery"
			_attack_timer = 0.0
	elif _attack_phase == "recovery":
		if _attack_timer >= _attack.recovery:
			_attack_phase = ""
			_attack = null
			if _buffered_action == "light":
				_buffered_action = ""
				_try_light()
			elif _buffered_action == "smash":
				_buffered_action = ""
				_try_smash()

func _apply_attack_hit() -> void:
	# The dungeon registers itself as the hit resolver via this group call.
	# Player asks the scene tree for enemies in range/arc and damages them.
	var forward: Vector3 = -transform.basis.z
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is EnemyBase and node.is_alive():
			var dist: float = global_position.distance_to(node.global_position)
			if dist > _attack.range + 1.0:
				continue
			if not CombatSystem.is_in_arc(forward, global_position, node.global_position, _attack.range + 1.0, _attack.arc_degrees):
				continue
			var dmg: float = CombatSystem.damage_with_direction(_attack.damage, forward, global_position, node.global_position)
			var killed: bool = node.take_damage(dmg, _attack.knockdown, global_position)
			_hitstop_timer = CombatSystem.hitstop_seconds(_attack, killed)
			if _settings != null and _settings.camera_shake_enabled and _attack.camera_shake > 0.0:
				_spring.position.x = randf_range(-0.08, 0.08) * _attack.camera_shake
			if _settings != null and _settings.vibration_enabled and killed:
				Input.start_joy_vibration(0, 0.4, 0.4, 0.15)

func _face_target(target: Node3D) -> void:
	var to: Vector3 = target.global_position - global_position
	_yaw = atan2(to.x, to.z)

func take_damage(amount: float) -> bool:
	if _iframes > 0.0 or _dead:
		return false
	hp -= amount
	hp_changed.emit(hp, data.max_hp)
	if hp <= 0.0:
		_dead = true
		died.emit()
		return true
	return false

func is_alive() -> bool:
	return not _dead

func heal(amount: float) -> void:
	hp = minf(data.max_hp, hp + amount)
	hp_changed.emit(hp, data.max_hp)
