class_name DungeonHUD
extends CanvasLayer
## HUD in Traditional Chinese. Gamepad-operable: all buttons are focusable.
## 繁體中文 HUD，支援手掣操作。

var _hp_label: Label
var _stamina_label: Label
var _sp_label: Label
var _message_label: Label
var _message_timer: float = 0.0
var _controls_label: Label

func setup(player: KarokPlayer, settings: SettingsManager) -> void:
	var hp := Label.new()
	hp.text = "體力：%d / %d" % [int(player.hp), int(player.data.max_hp)]
	hp.position = Vector2(24, 16)
	hp.add_theme_font_size_override("font_size", 28)
	add_child(hp)
	_hp_label = hp
	var st := Label.new()
	st.text = "耐力：%d / %d" % [int(player.stamina), int(player.data.max_stamina)]
	st.position = Vector2(24, 52)
	st.add_theme_font_size_override("font_size", 24)
	add_child(st)
	_stamina_label = st
	var sp := Label.new()
	sp.text = "SP：%d / %d" % [int(player.sp), int(player.data.max_sp)]
	sp.position = Vector2(24, 84)
	sp.add_theme_font_size_override("font_size", 24)
	add_child(sp)
	_sp_label = sp
	var msg := Label.new()
	msg.text = ""
	msg.position = Vector2(24, 140)
	msg.add_theme_font_size_override("font_size", 30)
	add_child(msg)
	_message_label = msg
	var controls := Label.new()
	controls.text = "Y 輕擊  X Smash  B 閃避  L1 抓取  R1 SP  L2 鎖定  Start 暫停"
	controls.position = Vector2(24, 1020)
	controls.add_theme_font_size_override("font_size", 22)
	add_child(controls)
	_controls_label = controls
	player.hp_changed.connect(update_hp)
	player.stamina_changed.connect(update_stamina)
	player.sp_changed.connect(update_sp)

func update_hp(hp: float, max_hp: float) -> void:
	if _hp_label != null:
		_hp_label.text = "體力：%d / %d" % [int(hp), int(max_hp)]

func update_stamina(value: float, max_value: float) -> void:
	if _stamina_label != null:
		_stamina_label.text = "耐力：%d / %d" % [int(value), int(max_value)]

func update_sp(value: float, max_value: float) -> void:
	if _sp_label != null:
		_sp_label.text = "SP：%d / %d" % [int(value), int(max_value)]

func show_message(text: String) -> void:
	if _message_label != null:
		_message_label.text = text
		_message_timer = 4.0

func _process(delta: float) -> void:
	if _message_timer > 0.0:
		_message_timer -= delta
		if _message_timer <= 0.0 and _message_label != null:
			_message_label.text = ""
