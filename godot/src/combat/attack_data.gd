class_name AttackData
extends Resource
## One attack definition. Data-driven: new attacks / classes add rows here,
## they never rewrite CombatSystem.
## 攻擊定義（數據驅動）：新招式 / 新職業只需加資料，不用改戰鬥核心。

@export var id: String = ""
@export var name_zh: String = ""
@export var damage: float = 10.0
@export var stamina_cost: float = 8.0
@export var windup: float = 0.12
@export var active_time: float = 0.12
@export var recovery: float = 0.25
@export var hitstop: float = 0.06
@export var range: float = 2.2
@export var arc_degrees: float = 90.0
@export var knockdown: bool = false
@export var is_smash: bool = false
@export var is_grab: bool = false
@export var is_sp: bool = false
@export var sp_cost: float = 0.0
@export var cooldown: float = 0.0
@export var camera_shake: float = 0.0
@export var description_zh: String = ""
