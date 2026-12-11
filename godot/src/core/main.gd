extends Node3D
## Entry point. The dungeon builds itself procedurally in _ready().
## 入口：副本由 DungeonManager 在 _ready() 以程式生成。

func _ready() -> void:
	var dungeon := DungeonManager.new()
	dungeon.name = "Dungeon"
	add_child(dungeon)
