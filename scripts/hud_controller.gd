extends CanvasLayer

@export var player_path: NodePath
var player: Node
var park_scene: Node
var hospital_scene: Node
var player_cam: Camera3D

var health_bar: ProgressBar
var weapon_label: Label
var objective_label: Label
var dialogue_box: PanelContainer
var speaker_label: Label
var subtitle_label: Label
var portrait_tex: TextureRect

var dialogue_lines: Array = []
var current_line_idx: int = 0
var is_opening: bool = true
var level_finished: bool = false

func _ready():
	if player_path:
		player = get_node_or_null(player_path)
	if player:
		player_cam = player.get_node_or_null("CameraPivot/Camera3D")
	park_scene = get_parent().get_node_or_null("ParkCutscene")
	hospital_scene = get_parent().get_node_or_null("HospitalCutscene")

	_build_hud()
	if player:
		player.health_changed.connect(_on_health_changed)
		player.weapon_switched.connect(_on_weapon_switched)

	await get_tree().process_frame
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.has_signal("enemy_died"):
			enemy.enemy_died.connect(_on_enemy_died)

	start_opening_cutscene()

func _build_hud():
	var top_vbox = VBoxContainer.new()
	top_vbox.position = Vector2(20, 20)
	add_child(top_vbox)

	health_bar = ProgressBar.new()
	health_bar.custom_minimum_size = Vector2(230, 22)
	health_bar.value = 100
	top_vbox.add_child(health_bar)

	weapon_label = Label.new()
	weapon_label.text = "سلاح: کلت کمری | تیر: 15"
	top_vbox.add_child(weapon_label)

	objective_label = Label.new()
	objective_label.text = "سکانس سینمایی: پارک"
	objective_label.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	top_vbox.add_child(objective_label)

	var crosshair = Label.new()
	crosshair.text = "+"
	crosshair.add_theme_font_size_override("font_size", 32)
	crosshair.set_anchors_preset(Control.PRESET_CENTER)
	add_child(crosshair)

	var move_root = Control.new()
	move_root.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	move_root.offset_left = 25
	move_root.offset_bottom = -25
	move_root.offset_top = -225
	move_root.offset_right = 225
	add_child(move_root)

	_create_move_btn(move_root, "▲", Vector2(65, 0), Vector2(0, -1))
	_create_move_btn(move_root, "▼", Vector2(65, 130), Vector2(0, 1))
	_create_move_btn(move_root, "◄", Vector2(0, 65), Vector2(-1, 0))
	_create_move_btn(move_root, "►", Vector2(130, 65), Vector2(1, 0))

	var act_root = Control.new()
	act_root.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	act_root.offset_right = -25
	act_root.offset_bottom = -25
	act_root.offset_left = -280
	act_root.offset_top = -225
	add_child(act_root)

	_create_action_btn(act_root, "شلیک", Vector2(140, 85), Vector2(115, 115), func(): if player: player.fire_weapon())
	_create_action_btn(act_root, "سلاح بعدی", Vector2(140, 5), Vector2(115, 65), func(): if player: player.switch_weapon())
	_create_action_btn(act_root, "مشت و لگد", Vector2(10, 115), Vector2(130, 90), func(): if player: player.punch_kick_combo())
	_create_action_btn(act_root, "چاقو", Vector2(10, 20), Vector2(130, 90), func():
		if player:
			player.current_weapon = 3
			player.fire_weapon()
	)

	dialogue_box = PanelContainer.new()
	dialogue_box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	dialogue_box.offset_left = 240
	dialogue_box.offset_right = -240
	dialogue_box.offset_top = -150
	dialogue_box.offset_bottom = -18
	add_child(dialogue_box)

	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 14)
	dialogue_box.add_child(hbox)

	portrait_tex = TextureRect.new()
	portrait_tex.custom_minimum_size = Vector2(92, 92)
	portrait_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	hbox.add_child(portrait_tex)

	var text_vbox = VBoxContainer.new()
	text_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(text_vbox)

	speaker_label = Label.new()
	speaker_label.add_theme_font_size_override("font_size", 19)
	speaker_label.add_theme_color_override("font_color", Color(1, 0.8, 0.2))
	text_vbox.add_child(speaker_label)

	subtitle_label = Label.new()
	subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle_label.add_theme_font_size_override("font_size", 17)
	text_vbox.add_child(subtitle_label)

	var next_btn = Button.new()
	next_btn.text = "ادامه ◄"
	next_btn.custom_minimum_size = Vector2(90, 50)
	next_btn.pressed.connect(_advance_dialogue)
	hbox.add_child(next_btn)

func _create_move_btn(parent: Control, txt: String, pos: Vector2, dir: Vector2):
	var btn = Button.new()
	btn.text = txt
	btn.position = pos
	btn.custom_minimum_size = Vector2(62, 62)
	btn.button_down.connect(func(): if player: player.set_move_input(dir))
	btn.button_up.connect(func(): if player: player.set_move_input(Vector2.ZERO))
	parent.add_child(btn)

func _create_action_btn(parent: Control, txt: String, pos: Vector2, sz: Vector2, callback: Callable):
	var btn = Button.new()
	btn.text = txt
	btn.position = pos
	btn.custom_minimum_size = sz
	btn.pressed.connect(callback)
	parent.add_child(btn)

func _on_health_changed(val: int):
	if health_bar:
		health_bar.value = val

func _on_weapon_switched(w_name: String, ammo_cnt: int):
	if weapon_label:
		var ammo_txt = "نامحدود" if ammo_cnt < 0 else str(ammo_cnt)
		weapon_label.text = "سلاح: %s | تیر: %s" % [w_name, ammo_txt]

func _on_enemy_died(_node, was_boss: bool):
	if was_boss and not level_finished:
		level_finished = true
		objective_label.text = "مرحله اول تکمیل شد!"
		start_ending_cutscene()

func start_opening_cutscene():
	is_opening = true
	if park_scene and park_scene.has_method("start_intro"):
		park_scene.start_intro()
	dialogue_lines = [
		{"name": "جواد (پارک)", "portrait": "res://assets/portraits/javad.jpg", "text": "آراد، رها! مواظب باشید زیاد دور نشید بابا..."},
		{"name": "افراد یونس", "portrait": "res://assets/portraits/abolfazl.jpg", "text": "دستور یونس اینه! بچه‌ها رو سوار ماشین کنید، معطل نکنید!"},
		{"name": "جواد (زخمی)", "portrait": "res://assets/portraits/javad.jpg", "text": "آخ... دست نزنید به بچه‌ها... محدثه..."},
		{"name": "دکتر معراج (بیمارستان)", "portrait": "res://assets/portraits/meraj.jpg", "text": "محدثه خانم نگران نباشید، گلوله به نقاط حیاتی جواد نخورده، الان تحت مراقبته."},
		{"name": "یونس (تماس تلفنی)", "portrait": "res://assets/portraits/younes.jpg", "text": "اگه آراد و رها رو سالم می‌خوای، مدارکی که دستت هست رو بیار... وگرنه دیگه رنگشون رو نمی‌بینی!"},
		{"name": "محدثه", "portrait": "res://assets/portraits/mohaddeseh.jpg", "text": "قسم می‌خورم تک‌تک‌تون رو پیدا می‌کنم و بچه‌هام رو پس می‌گیرم!"}
	]
	current_line_idx = 0
	_show_dialogue_line()

func start_ending_cutscene():
	is_opening = false
	dialogue_lines = [
		{"name": "معصوم", "portrait": "res://assets/portraits/younes.jpg", "text": "دیر رسیدی... یونس بچه‌ها رو به سمت مرز برده!"},
		{"name": "سوده", "portrait": "res://assets/portraits/soudeh.jpg", "text": "محدثه! رد ماشین یونس رو تو جاده کوهستانی زدیم، آماده حرکت شو!"},
		{"name": "محدثه", "portrait": "res://assets/portraits/mohaddeseh.jpg", "text": "پایان مرحله اول — آماده ورود به مرحله دوم..."}
	]
	current_line_idx = 0
	_show_dialogue_line()

func _show_dialogue_line():
	if current_line_idx >= dialogue_lines.size():
		dialogue_box.visible = false
		if is_opening:
			is_opening = false
			objective_label.text = "ماموریت: نگهبانان را از سر راه بردار و معصوم را شکست بده"
			if park_scene and park_scene.has_method("end_intro"):
				park_scene.end_intro(player_cam)
		return

	if is_opening:
		if current_line_idx == 1 and park_scene and park_scene.has_method("set_stage"):
			park_scene.set_stage(1)
		elif current_line_idx == 2 and park_scene and park_scene.has_method("set_stage"):
			park_scene.set_stage(2)
		elif current_line_idx == 3:
			objective_label.text = "سکانس سینمایی: بیمارستان"
			if park_scene:
				park_scene.active = false
			if hospital_scene and hospital_scene.has_method("activate"):
				hospital_scene.activate()

	dialogue_box.visible = true
	var item = dialogue_lines[current_line_idx]
	speaker_label.text = item["name"]
	subtitle_label.text = item["text"]
	var p_path = item["portrait"]
	if ResourceLoader.exists(p_path):
		portrait_tex.texture = load(p_path)
	else:
		portrait_tex.texture = null

func _advance_dialogue():
	current_line_idx += 1
	_show_dialogue_line()
