class_name EnemyBase
extends CharacterBody3D
## Generic enemy AI: chase -> attack -> hitstun -> knockdown -> dead.
## Data comes from CharacterData; new enemy types add data, not code.
## 通用敵人 AI：追擊、攻擊、硬直、擊倒、死亡。

signal died(enemy: EnemyBase)

const GRAVITY := 20.0

var data: CharacterData
var hp: float = 10.0
var state: String = "idle" # idle, chase, windup, active, recovery, hitstun, knockdown, dead
var target: Node3D = null
var _state_timer: float = 0.0
var _attack: AttackData = null
var _hit_done: bool = false
var _body_mesh: MeshInstance3D
var _color: Color = Color(0.3, 0.6, 0.3)
var _flash_timer: float = 0.0

func setup(p_data: CharacterData, p_target: Node3D, color: Color) -> void:
	data = p_data
	target = p_target
	_color = color
	hp = data.max_hp

func _ready() -> void:
	add_to_group("enemies")
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.45
	cap.height = 1.6
	col.shape = cap
	col.position.y = 0.8
	add_child(col)
	_body_mesh = MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.45
	mesh.height = 1.6
	_body_mesh.mesh = mesh
	_body_mesh.position.y = 0.8
	var mat := StandardMaterial3D.new()
	mat.albedo_color = _color
	_body_mesh.material_override = mat
	add_child(_body_mesh)

func is_alive() -> bool:
	return state != "dead"

func _physics_process(delta: float) -> void:
	if state == "dead":
		return
	_flash_timer = maxf(0.0, _flash_timer - delta)
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.5
	match state:
		"idle", "chase":
			_update_chase(delta)
		"windup", "active", "recovery":
			_update_attack(delta)
		"hitstun", "knockdown":
			_state_timer -= delta
			velocity.x = 0.0
			velocity.z = 0.0
			if _state_timer <= 0.0:
				state = "chase"
	move_and_slide()

func _update_chase(delta: float) -> void:
	if target == null or not (target as KarokPlayer).is_alive():
		velocity.x = 0.0
		velocity.z = 0.0
		return
	var to: Vector3 = target.global_position - global_position
	to.y = 0.0
	var dist: float = to.length()
	var attack: AttackData = data.attacks[0] if data.attacks.size() > 0 else null
	if attack != null and dist <= attack.range:
		_start_attack(attack)
		return
	var dir: Vector3 = to.normalized() if dist > 0.01 else Vector3.ZERO
	velocity.x = dir.x * data.walk_speed
	velocity.z = dir.z * data.walk_speed
	if dir.length() > 0.1:
		rotation.y = atan2(dir.x, dir.z)

func _start_attack(attack: AttackData) -> void:
	_attack = attack
	state = "windup"
	_state_timer = attack.windup
	_hit_done = false
	velocity.x = 0.0
	velocity.z = 0.0

func _update_attack(delta: float) -> void:
	_state_timer -= delta
	if state == "windup" and _state_timer <= 0.0:
		state = "active"
		_state_timer = _attack.active_time
	elif state == "active":
		if not _hit_done:
			_hit_done = true
			_apply_hit()
		if _state_timer <= 0.0:
			state = "recovery"
			_state_timer = _attack.recovery
	elif state == "recovery" and _state_timer <= 0.0:
		state = "chase"

func _apply_hit() -> void:
	if target == null:
		return
	var forward: Vector3 = -transform.basis.z
	if CombatSystem.is_in_arc(forward, global_position, target.global_position, _attack.range + 0.5, _attack.arc_degrees):
		if target is KarokPlayer:
			(target as KarokPlayer).take_damage(_attack.damage)

func take_damage(amount: float, knockdown: bool, from_pos: Vector3) -> bool:
	if state == "dead":
		return false
	hp -= amount
	_flash_timer = 0.12
	if _body_mesh != null:
		var mat := _body_mesh.material_override as StandardMaterial3D
		if mat != null:
			mat.emission_enabled = true
			mat.emission = Color(1, 0.2, 0.2)
			mat.emission_energy_multiplier = 0.8
	if hp <= 0.0:
		state = "dead"
		visible = false
		# Disable collision so the corpse does not block the player.
		for child in get_children():
			if child is CollisionShape3D:
				(child as CollisionShape3D).set_deferred("disabled", true)
		died.emit(self)
		return true
	if knockdown:
		state = "knockdown"
		_state_timer = 0.9
	else:
		state = "hitstun"
		_state_timer = 0.35
	_attack = null
	return false

func _process(_delta: float) -> void:
	if _flash_timer <= 0.0 and _body_mesh != null:
		var mat := _body_mesh.material_override as StandardMaterial3D
		if mat != null and mat.emission_enabled:
			mat.emission_enabled = false
