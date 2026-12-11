class_name KarokData
extends RefCounted
## Karok — 卡魯. Heavy pillar / cestus fighter. Grab & throw, burst.
## All numbers live here; CombatSystem never hard-codes a character.
## 卡魯數據：重柱 / 拳套、抓取投擲、爆發。數值集中在此。

static func _attack(id: String, name_zh: String, damage: float, stamina: float, windup: float, active: float, recovery: float, hitstop: float, range_m: float, arc: float, knockdown: bool, is_smash: bool, is_grab: bool, is_sp: bool, sp_cost: float, cooldown: float, shake: float, desc: String) -> AttackData:
	var a := AttackData.new()
	a.id = id
	a.name_zh = name_zh
	a.damage = damage
	a.stamina_cost = stamina
	a.windup = windup
	a.active_time = active
	a.recovery = recovery
	a.hitstop = hitstop
	a.range = range_m
	a.arc_degrees = arc
	a.knockdown = knockdown
	a.is_smash = is_smash
	a.is_grab = is_grab
	a.is_sp = is_sp
	a.sp_cost = sp_cost
	a.cooldown = cooldown
	a.camera_shake = shake
	a.description_zh = desc
	return a

static func build() -> CharacterData:
	var c := CharacterData.new()
	c.id = "karok"
	c.name_zh = "卡魯"
	c.name_en = "Karok"
	c.max_hp = 320.0
	c.max_stamina = 100.0
	c.stamina_regen = 20.0
	c.walk_speed = 3.6
	c.run_speed = 6.4
	c.dodge_cost = 18.0
	c.dodge_iframes = 0.28
	c.max_sp = 100.0
	c.weapon_zh = "巨柱"
	c.description_zh = "重型巨漢：巨柱重擊、抓取投擲、爆發。沒有盾牌格擋，L1 是抓取。"
	c.attacks = [
		_attack("light_1", "普攻一段", 14.0, 6.0, 0.10, 0.10, 0.22, 0.05, 2.4, 90.0, false, false, false, false, 0.0, 0.0, 0.1, "巨柱橫掃"),
		_attack("light_2", "普攻二段", 16.0, 6.0, 0.10, 0.10, 0.22, 0.05, 2.4, 90.0, false, false, false, false, 0.0, 0.0, 0.1, "巨柱反手橫掃"),
		_attack("light_3", "普攻三段", 20.0, 8.0, 0.14, 0.12, 0.28, 0.06, 2.6, 100.0, false, false, false, false, 0.0, 0.0, 0.2, "巨柱上挑"),
		_attack("light_4", "普攻四段", 24.0, 8.0, 0.14, 0.12, 0.30, 0.06, 2.6, 100.0, false, false, false, false, 0.0, 0.0, 0.2, "巨柱重砸"),
		_attack("smash_1", "Smash 一段", 38.0, 16.0, 0.28, 0.14, 0.45, 0.10, 2.8, 110.0, true, true, false, false, 0.0, 0.0, 0.4, "一段普攻後重擊：巨柱下砸"),
		_attack("smash_2", "Smash 二段", 48.0, 18.0, 0.32, 0.14, 0.50, 0.11, 3.0, 120.0, true, true, false, false, 0.0, 0.0, 0.5, "二段普攻後重擊：巨柱橫掃"),
		_attack("smash_3", "Smash 三段", 60.0, 20.0, 0.38, 0.16, 0.55, 0.12, 3.2, 120.0, true, true, false, false, 0.0, 0.0, 0.6, "三段普攻後重擊：巨柱迴旋"),
		_attack("smash_4", "Smash 四段", 78.0, 24.0, 0.45, 0.18, 0.65, 0.14, 3.4, 140.0, true, true, false, false, 0.0, 0.0, 0.8, "四段普攻後重擊：巨柱爆發重砸，擊倒"),
		_attack("grab", "抓取投擲", 30.0, 14.0, 0.20, 0.20, 0.50, 0.08, 1.8, 70.0, true, false, true, false, 0.0, 3.0, 0.4, "L1：抓起敵人向前投擲，撞到其他敵人亦有傷害"),
		_attack("sp_burst", "爆發重擊", 120.0, 0.0, 0.50, 0.20, 0.70, 0.16, 4.0, 160.0, true, true, false, true, 50.0, 8.0, 1.0, "R1 SP 技：巨柱爆發，範圍重擊，SP 50"),
	]
	return c

static func enemy_gnoll() -> CharacterData:
	var c := CharacterData.new()
	c.id = "gnoll"
	c.name_zh = "豺狼人"
	c.max_hp = 45.0
	c.max_stamina = 50.0
	c.walk_speed = 3.0
	c.run_speed = 4.5
	c.description_zh = "北方廢墟小怪：近戰爪擊。"
	c.attacks = [
		_attack("claw", "爪擊", 10.0, 0.0, 0.30, 0.10, 0.40, 0.04, 1.8, 70.0, false, false, false, false, 0.0, 0.0, 0.0, "爪擊"),
	]
	return c

static func enemy_gnoll_archer() -> CharacterData:
	var c := CharacterData.new()
	c.id = "gnoll_archer"
	c.name_zh = "豺狼射手"
	c.max_hp = 32.0
	c.max_stamina = 50.0
	c.walk_speed = 2.6
	c.run_speed = 3.8
	c.description_zh = "北方廢墟小怪：遠程投擲，保持距離。"
	c.attacks = [
		_attack("throw", "投擲", 8.0, 0.0, 0.40, 0.10, 0.50, 0.03, 9.0, 30.0, false, false, false, false, 0.0, 0.0, 0.0, "投擲石塊"),
	]
	return c

static func enemy_gnoll_brute() -> CharacterData:
	var c := CharacterData.new()
	c.id = "gnoll_brute"
	c.name_zh = "豺狼壯漢"
	c.max_hp = 90.0
	c.max_stamina = 50.0
	c.walk_speed = 2.2
	c.run_speed = 3.2
	c.description_zh = "北方廢墟精英小怪：重型揮擊，較多血。"
	c.attacks = [
		_attack("heavy_swing", "重揮", 18.0, 0.0, 0.55, 0.14, 0.60, 0.06, 2.4, 90.0, true, true, false, false, 0.0, 0.0, 0.0, "重型揮擊"),
	]
	return c

static func boss_chieftain() -> CharacterData:
	var c := CharacterData.new()
	c.id = "gnoll_chieftain"
	c.name_zh = "赤怒酋長"
	c.max_hp = 600.0
	c.max_stamina = 100.0
	c.walk_speed = 2.4
	c.run_speed = 4.0
	c.description_zh = "北方廢墟 Boss：巨槌。階段 1 迴旋、階段 2 直劈、階段 3 狂暴連擊。可破壞部位：頭盔、肩甲。"
	c.attacks = [
		_attack("spin", "迴旋巨槌", 22.0, 0.0, 0.77, 0.17, 0.77, 0.08, 3.6, 360.0, true, true, false, false, 0.0, 0.0, 0.0, "全周迴旋，向側邊閃避"),
		_attack("slam", "正面下砸", 32.0, 0.0, 1.00, 0.16, 1.09, 0.10, 3.4, 80.0, true, true, false, false, 0.0, 0.0, 0.0, "正面下砸，向側邊閃避"),
		_attack("charge", "衝鋒", 26.0, 0.0, 0.50, 0.30, 0.70, 0.08, 3.0, 60.0, true, true, false, false, 0.0, 0.0, 0.0, "衝鋒撞擊"),
		_attack("enrage_combo", "狂暴連擊", 18.0, 0.0, 0.35, 0.12, 0.40, 0.06, 3.2, 100.0, false, true, false, false, 0.0, 0.0, 0.0, "階段 3 狂暴三連擊"),
	]
	return c
