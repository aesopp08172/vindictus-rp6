class_name CombatSystem
extends RefCounted
## Pure combat maths — no nodes, no rendering, fully unit-testable.
## 純戰鬥計算，不依賴場景，方便單元測試。
##
## Vindictus Smash rule (this slice):
##   light x1 -> smash_1, light x2 -> smash_2, light x3 -> smash_3,
##   light x4+ -> smash_4.  A Smash consumes the light chain.

const LIGHT_CHAIN_MAX := 4

static func smash_id_for_light_count(light_count: int) -> String:
	var n: int = clampi(light_count, 1, LIGHT_CHAIN_MAX)
	return "smash_%d" % n

static func stamina_after(cost: float, current: float) -> float:
	return maxf(0.0, current - cost)

static func can_afford(cost: float, current: float) -> bool:
	return current >= cost

static func damage_with_direction(base: float, attacker_forward: Vector3, attacker_pos: Vector3, target_pos: Vector3) -> float:
	# Hits from the front / side do full damage; hits from behind the
	# attacker (target behind the swing) are weakened — direction matters.
	var to_target: Vector3 = target_pos - attacker_pos
	to_target.y = 0.0
	if to_target.length() < 0.001:
		return base
	var dot: float = attacker_forward.normalized().dot(to_target.normalized())
	if dot < -0.3:
		return base * 0.5
	return base

static func hitstop_seconds(attack: AttackData, killed: bool) -> float:
	if killed:
		return attack.hitstop * 1.8
	return attack.hitstop

static func is_in_arc(attacker_forward: Vector3, attacker_pos: Vector3, target_pos: Vector3, range_m: float, arc_degrees: float) -> bool:
	var to_target: Vector3 = target_pos - attacker_pos
	to_target.y = 0.0
	if to_target.length() > range_m:
		return false
	if to_target.length() < 0.001:
		return true
	var angle: float = rad_to_deg(attacker_forward.normalized().angle_to(to_target.normalized()))
	return angle <= arc_degrees * 0.5

static func boss_phase_for_hp(hp: float, max_hp: float) -> int:
	if max_hp <= 0.0:
		return 1
	var frac: float = hp / max_hp
	if frac > 0.66:
		return 1
	if frac > 0.33:
		return 2
	return 3
