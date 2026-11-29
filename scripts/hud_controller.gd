extends CanvasLayer

@export var player_path: NodePath
var player: Node

var health_bar: ProgressBar
var weapon_label: Label
var mission_label: Label
var dialogue_box: PanelContainer
var speaker_label: Label
var subtitle_label: Label
var portrait_tex: TextureRect
var voice_player: AudioStreamPlayer

var dialogue_lines: Array = []
var current_line_idx: int = 0
var on_cutscene_done: Callable

func _ready():
	if player_path:
		player = get_node_or_null(player_path)
	voice_player = AudioStreamPlayer.new()
	add_child(voice_player)
	_build_hud()
	if player:
		player.health_changed.connect(_on_health_changed)
		player.weapon_switched.connect(_on_weapon_switched)

func _build_hud():
	var top_vbox = VBoxContainer.new()
	top_vbox.position = Vector2(24, 20)
	add_child(top_vbox)

	health_bar = ProgressBar.new()
	health_bar.custom_minimum_size = Vector2(260, 26)
	health_bar.value = 100
	top_vbox.add_child(health_bar)

	weapon_label = Label.new()
	weapon_label.text = "سلاح: کلاشینکف AK-47 | تیر: 30"
	weapon_label.add_theme_font_size_override("font_size", 18)
	top_vbox.add_child(weapon_label)

	mission_label = Label.new()
	mission_label.text = "ماموریت: از میان نگهبانان عبور کن و معصوم را شکست بده"
	mission_label.add_theme_font_size_override("font_size", 18)
	mission_label.add_theme_color_override("font_color", Color(0.4, 1.0, 0.5))
	top_vbox.add_child(mission_label)

	var crosshair = Label.new()
	crosshair.text = "+"
	crosshair.add_theme_font_size_override("font_size", 36)
	crosshair.add_theme_color_override("font_color", Color(1, 0.2, 0.2))
	crosshair.set_anchors_preset(Control.PRESET_CENTER)
	add_child(crosshair)

	_create_move_btn("▲", Vector2(105, 450), Vector2(0, -1))
	_create_move_btn("▼", Vector2(105, 595), Vector2(0, 1))
	_create_move_btn("◄", Vector2(25, 522), Vector2(-1, 0))
	_create_move_btn("►", Vector2(185, 522), Vector2(1, 0))

	_create_action_btn("شلیک", Vector2(1080, 500), Vector2(150, 150), func(): if player: player.fire_weapon())
	_create_action_btn("تغییر سلاح", Vector2(1080, 390), Vector2(150, 85), func(): if player: player.switch_weapon())
	_create_action_btn("مشت و لگد", Vector2(920, 540), Vector2(140, 100), func(): if player: player.punch_kick_combo())
	_create_action_btn("چاقو", Vector2(920, 420), Vector2(140, 100), func():
		if player:
			player.current_weapon = 3
			player.fire_weapon()
	)

	dialogue_box = PanelContainer.new()
	dialogue_box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	dialogue_box.offset_left = 270
	dialogue_box.offset_right = -270
	dialogue_box.offset_top = -180
	dialogue_box.offset_bottom = -20
	add_child(dialogue_box)

	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 18)
	dialogue_box.add_child(hbox)

	portrait_tex = TextureRect.new()
	portrait_tex.custom_minimum_size = Vector2(120, 120)
	portrait_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	hbox.add_child(portrait_tex)

	var text_vbox = VBoxContainer.new()
	text_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(text_vbox)

	speaker_label = Label.new()
	speaker_label.add_theme_font_size_override("font_size", 22)
	speaker_label.add_theme_color_override("font_color", Color(1, 0.85, 0.2))
	text_vbox.add_child(speaker_label)

	subtitle_label = Label.new()
	subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle_label.add_theme_font_size_override("font_size", 19)
	text_vbox.add_child(subtitle_label)

	var next_btn = Button.new()
	next_btn.text = "ادامه ◄"
	next_btn.custom_minimum_size = Vector2(115, 65)
	next_btn.pressed.connect(_advance_dialogue)
	hbox.add_child(next_btn)

func _create_move_btn(txt: String, pos: Vector2, dir: Vector2):
	var btn = Button.new()
	btn.text = txt
	btn.position = pos
	btn.custom_minimum_size = Vector2(85, 85)
	btn.add_theme_font_size_override("font_size", 26)
	btn.button_down.connect(func(): if player: player.set_move_input(dir))
	btn.button_up.connect(func(): if player: player.set_move_input(Vector2.ZERO))
	add_child(btn)

func _create_action_btn(txt: String, pos: Vector2, sz: Vector2, callback: Callable):
	var btn = Button.new()
	btn.text = txt
	btn.position = pos
	btn.custom_minimum_size = sz
	btn.add_theme_font_size_override("font_size", 20)
	btn.pressed.connect(callback)
	add_child(btn)

func _on_health_changed(val: int):
	if health_bar:
		health_bar.value = val

func _on_weapon_switched(w_name: String, ammo_cnt: int):
	if weapon_label:
		var ammo_txt = "نامحدود" if ammo_cnt < 0 else str(ammo_cnt)
		weapon_label.text = "سلاح: %s | تیر: %s" % [w_name, ammo_txt]

func play_custom_cutscene(lines: Array, callback: Callable = Callable()):
	dialogue_lines = lines
	current_line_idx = 0
	on_cutscene_done = callback
	_show_dialogue_line()

func _show_dialogue_line():
	if current_line_idx >= dialogue_lines.size():
		dialogue_box.visible = false
		if voice_player:
			voice_player.stop()
		if on_cutscene_done.is_valid():
			on_cutscene_done.call()
		return
	dialogue_box.visible = true
	var item = dialogue_lines[current_line_idx]
	speaker_label.text = item["name"]
	subtitle_label.text = item["text"]
	
	var p_path = item.get("portrait", "")
	if p_path != "" and ResourceLoader.exists(p_path):
		portrait_tex.texture = load(p_path)
		
	var v_path = item.get("voice", "")
	if v_path != "" and ResourceLoader.exists(v_path) and voice_player:
		voice_player.stream = load(v_path)
		voice_player.play()
		
	if item.has("cam_pos") and item.has("cam_look"):
		var cam = get_node_or_null("/root/Level_1/CutsceneCamera")
		if cam:
			var tw = create_tween()
			tw.tween_property(cam, "global_position", item["cam_pos"], 1.2)
			cam.look_at(item["cam_look"], Vector3.UP)

func _advance_dialogue():
	current_line_idx += 1
	_show_dialogue_line()
