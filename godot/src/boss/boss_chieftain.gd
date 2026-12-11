class_name BossChieftain
extends EnemyBase
## 赤怒酋長 — Northern Ruins Boss.
## 3 phases (HP >66% / >33% / <=33%), multiple attacks, part destruction.
## 部位破壞：頭盔 (helmet) 與肩甲 (shoulder) 各有獨立 HP；破壞後 Boss
## 受擊傷害 +25%，並掉落額外裝備。未破壞前仍可通關。

signal part_destroyed(part_name: String)
signal phase_changed(phase: int)

var phase: int = 1
var helmet_hp: float = 120.0
var shoulder_hp: float = 120.0
var helmet_broken: bool = false
var shoulder_broken: bool = false
var _enraged: bool = false

func setup_boss(p_data: CharacterData, p_target: Node3D) -> void:
	setup(p_data, p_target, Color(0.7, 0.25, 0.2))
	hp = data.max_hp

func _update_chase(delta: float) -> void:
	_update_phase()
	if target == null:
		return
	var to: Vector3 = target.global_position - global_position
	to.y = 0.0
	var dist: float = to.length()
	var attack: AttackData = _choose_attack(dist)
	if attack != null and dist <= attack.range:
		_start_attack(attack)
		return
	var dir: Vector3 = to.normalized() if dist > 0.01 else Vector3.ZERO
	var speed: float = data.run_speed if phase >= 3 else data.walk_speed
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	if dir.length() > 0.1:
		rotation.y = atan2(dir.x, dir.z)

func _update_phase() -> void:
	var new_phase: int = CombatSystem.boss_phase_for_hp(hp, data.max_hp)
	if new_phase != phase:
		phase = new_phase
		phase_changed.emit(phase)

func _choose_attack(dist: float) -> AttackData:
	if phase == 1:
		return data.get_attack("spin")
	if phase == 2:
		if dist > 4.0:
			return data.get_attack("charge")
		return data.get_attack("slam")
	# Phase 3: enraged combo, faster.
	return data.get_attack("enrage_combo")

func take_damage(amount: float, knockdown: bool, from_pos: Vector3) -> bool:
	# Part destruction: first hits chip the helmet, then the shoulder.
	# (Simplified, deterministic: every 120 damage breaks one part.)
	var effective: float = amount
	if helmet_broken or shoulder_broken:
		effective = amount * 1.25
	var was_alive: bool = is_alive()
	var killed: bool = super.take_damage(effective, knockdown, from_pos)
	if was_alive and not helmet_broken:
		helmet_hp -= effective
		if helmet_hp <= 0.0:
			helmet_broken = true
			part_destroyed.emit("頭盔")
	elif was_alive and not shoulder_broken:
		shoulder_hp -= effective
		if shoulder_hp <= 0.0:
			shoulder_broken = true
			part_destroyed.emit("肩甲")
	return killed
