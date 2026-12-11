class_name CharacterData
extends Resource
## Playable-character / enemy definition. Data-driven.
## 角色定義（數據驅動）：職業、敵人、Boss 全部用呢個格式。

@export var id: String = ""
@export var name_zh: String = ""
@export var name_en: String = ""
@export var max_hp: float = 100.0
@export var max_stamina: float = 100.0
@export var stamina_regen: float = 22.0
@export var walk_speed: float = 4.0
@export var run_speed: float = 7.0
@export var dodge_cost: float = 18.0
@export var dodge_iframes: float = 0.28
@export var max_sp: float = 100.0
@export var weapon_zh: String = ""
@export var attacks: Array[AttackData] = []
@export var description_zh: String = ""

func get_attack(attack_id: String) -> AttackData:
	for a in attacks:
		if a.id == attack_id:
			return a
	return null
