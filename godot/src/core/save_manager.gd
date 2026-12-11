class_name SaveManager
extends RefCounted
## Local save only — user://save.json. No server, no login.
## 本機存檔：通關次數、等級、掉落裝備、Boss 擊殺。

const PATH := "user://save.json"

static func default_data() -> Dictionary:
	return {
		"version": 1,
		"karok_level": 1,
		"karok_xp": 0,
		"dungeon_clears": 0,
		"boss_kills": 0,
		"deaths": 0,
		"equipment": [],
		"best_clear_time_sec": 0.0,
	}

static func load_data() -> Dictionary:
	var data: Dictionary = default_data()
	if not FileAccess.file_exists(PATH):
		return data
	var text: String = FileAccess.get_file_as_string(PATH)
	var parsed: Variant = JSON.parse_string(text)
	if parsed is Dictionary:
		for k in parsed:
			data[k] = parsed[k]
	return data

static func save_data(data: Dictionary) -> bool:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data))
	return true

static func record_clear(data: Dictionary, clear_time_sec: float, drop_name: String) -> Dictionary:
	data["dungeon_clears"] = int(data.get("dungeon_clears", 0)) + 1
	data["boss_kills"] = int(data.get("boss_kills", 0)) + 1
	data["karok_xp"] = int(data.get("karok_xp", 0)) + 100
	var best: float = float(data.get("best_clear_time_sec", 0.0))
	if best <= 0.0 or clear_time_sec < best:
		data["best_clear_time_sec"] = clear_time_sec
	if drop_name != "":
		var eq: Array = data.get("equipment", [])
		eq.append(drop_name)
		data["equipment"] = eq
	return data
