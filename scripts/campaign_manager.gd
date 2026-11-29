extends Node3D

@onready var hud = get_node_or_null("../HUD")
@onready var player = get_node_or_null("../Player")
@onready var media = get_node_or_null("../MediaController")
@onready var credits = get_node_or_null("../EndCredits")
@onready var cutscene_cam: Camera3D = get_node_or_null("../CutsceneCamera")

var current_stage: int = 1
var dynamic_props: Array = []

const STAGE_INFO = {
	1: {
		"title": "مرحله ۱: پایگاه انبار متروکه",
		"boss": "معصوم",
		"boss_hp": 220,
		"sky_top": Color(0.14, 0.30, 0.55),
		"intro_clip": "intro_park_hospital",
		"subtitles": [
			{"name": "میلاد", "portrait": "res://assets/portraits/milad.jpg", "text": "محدثه، سلاح‌ها آماده‌ست. فرمانده این انبار «معصوم» هست؛ مراقب بشکه‌های انفجاری و کمین‌ها باش."},
			{"name": "محدثه", "portrait": "res://assets/portraits/mohaddeseh.jpg", "text": "تا سرنخ بچه‌هام رو نگیرم از اینجا بیرون نمیام!"}
		]
	},
	2: {
		"title": "مرحله ۲: برج مخابراتی و سرورها",
		"boss": "مهدیه",
		"boss_hp": 280,
		"sky_top": Color(0.08, 0.14, 0.32),
		"intro_clip": "",
		"subtitles": [
			{"name": "محدثه", "portrait": "res://assets/portraits/mohaddeseh.jpg", "text": "رد تماس یونس به این برج مخابراتی می‌رسه. مهدیه کلید رمز سرورها رو داره."}
		]
	},
	3: {
		"title": "مرحله ۳: محاصره کارخانه و بازگشت جواد",
		"boss": "آسیه",
		"boss_hp": 340,
		"sky_top": Color(0.45, 0.22, 0.12),
		"intro_clip": "stage3_javad_arrive",
		"subtitles": [
			{"name": "محدثه", "portrait": "res://assets/portraits/mohaddeseh.jpg", "text": "محاصره شدم! مهماتم داره تموم میشه..."},
			{"name": "جواد (ورود با موتور)", "portrait": "res://assets/portraits/javad.jpg", "text": "فکر کردید محدثه تنهاست؟! سر و کله‌تون رو با خاک یکسان می‌کنم!"},
			{"name": "محدثه", "portrait": "res://assets/portraits/mohaddeseh.jpg", "text": "جواد! خوش اومدی، حالا دو نفری حسابشون رو می‌رسیم!"}
		]
	},
	4: {
		"title": "مرحله ۴: عمارت یونس (پشتیبانی ابوالفضل)",
		"boss": "حدیثه",
		"boss_hp": 400,
		"sky_top": Color(0.06, 0.08, 0.18),
		"intro_clip": "stage4_soudeh_abolfazl",
		"subtitles": [
			{"name": "سوده", "portrait": "res://assets/portraits/soudeh.jpg", "text": "نقشه کامل عمارت رو به ابوالفضل دادم، مراقب خودتون باشید."},
			{"name": "ابوالفضل", "portrait": "res://assets/portraits/abolfazl.jpg", "text": "عمو جواد، سیستم امنیتی عمارت رو هک کردم، راه براتون بازه!"}
		]
	},
	5: {
		"title": "مرحله ۵: تونل انتقال و کاروان یونس",
		"boss": "ملیحه",
		"boss_hp": 460,
		"sky_top": Color(0.22, 0.24, 0.28),
		"intro_clip": "",
		"subtitles": [
			{"name": "جواد", "portrait": "res://assets/portraits/javad.jpg", "text": "آراد و رها توی همین کاروان هستن، راه تونل رو ببند محدثه!"}
		]
	},
	6: {
		"title": "مرحله ۶: پناهگاه زیرزمینی",
		"boss": "محمد جواد",
		"boss_hp": 550,
		"sky_top": Color(0.18, 0.05, 0.05),
		"intro_clip": "",
		"subtitles": [
			{"name": "محدثه", "portrait": "res://assets/portraits/mohaddeseh.jpg", "text": "فقط یک قدم تا یونس مونده؛ محافظ ارشدش رو باید شکست بدیم."}
		]
	},
	7: {
		"title": "مرحله ۷: باند هلیکوپتر و نجات آراد و رها",
		"boss": "یونس",
		"boss_hp": 750,
		"sky_top": Color(0.55, 0.28, 0.12),
		"intro_clip": "stage7_younes_finale",
		"subtitles": [
			{"name": "یونس", "portrait": "res://assets/portraits/younes.jpg", "text": "دیگه راه فراری ندارید! یا مدارک یا بچه‌ها!"},
			{"name": "آراد و رها", "portrait": "res://assets/portraits/kids.jpg", "text": "مامان! بابا! ما اینجاییم!"},
			{"name": "محدثه و جواد", "portrait": "res://assets/portraits/mohaddeseh.jpg", "text": "کارِت تمومه یونس!"}
		]
	}
}

func _ready():
	start_stage(1)

func start_stage(stage_num: int):
	current_stage = stage_num
	_clear_dynamic_props()
	var info = STAGE_INFO[stage_num]
	
	# بازگرداندن بازیکن به نقطه شروع مرحله
	if player:
		player.global_position = Vector3(0, 1.0, 8)
		player.rotation = Vector3.ZERO
	
	# اسپاون کردن غول همان مرحله
	_spawn_stage_boss(info["boss"], info["boss_hp"])
	
	if media:
		media.play_stage_music(stage_num)
		if info["intro_clip"] != "":
			media.play_cutscene_clip(info["intro_clip"], Callable(self, "_begin_stage_action"))
			return
	_begin_stage_action()

func _clear_dynamic_props():
	for p in dynamic_props:
		if is_instance_valid(p):
			p.queue_free()
	dynamic_props.clear()

func _spawn_stage_boss(boss_name: String, hp: int):
	var boss_script = load("res://scripts/enemy_ai.gd")
	var builder_script = load("res://scripts/character_builder.gd")
	
	# ۲ نگهبان + ۱ غول اصلی در هر مرحله
	var positions = [Vector3(-5, 0.6, -6), Vector3(5, 0.6, -10), Vector3(0, 0.6, -18)]
	for i in range(3):
		var is_b = (i == 2)
		var enemy = CharacterBody3D.new()
		enemy.position = positions[i]
		enemy.set_script(boss_script)
		enemy.enemy_name = boss_name if is_b else "نگهبان یونس"
		enemy.max_health = hp if is_b else 85
		enemy.is_boss = is_b
		
		var col = CollisionShape3D.new()
		var cap = CapsuleShape3D.new()
		cap.radius = 0.4; cap.height = 1.8
		col.shape = cap; col.position = Vector3(0, 0.9, 0)
		enemy.add_child(col)
		
		var vis = Node3D.new()
		vis.name = "EnemyVisual"
		vis.set_script(builder_script)
		vis.use_soldier_model = true
		vis.scale_factor = 1.18 if is_b else 1.0
		enemy.add_child(vis)
		
		get_parent().add_child(enemy)
		dynamic_props.append(enemy)

func _begin_stage_action():
	var info = STAGE_INFO[current_stage]
	if hud and hud.has_method("set_mission_text"):
		hud.set_mission_text("%s | غول مرحله: %s" % [info["title"], info["boss"]])
	
	if current_stage == 3:
		_trigger_javad_motorcycle_3d_cutscene()
	elif current_stage == 7:
		_trigger_helicopter_3d_cutscene()
	else:
		if hud and hud.has_method("play_custom_cutscene"):
			hud.play_custom_cutscene(info["subtitles"], Callable(self, "_enable_player_camera"))
		else:
			_enable_player_camera()

func _trigger_javad_motorcycle_3d_cutscene():
	if cutscene_cam:
		cutscene_cam.global_position = Vector3(5.5, 2.4, 11)
		cutscene_cam.look_at(Vector3(1.5, 1.0, 5), Vector3.UP)
		cutscene_cam.current = true
	
	var bike = Node3D.new()
	bike.position = Vector3(24, 0.6, 5)
	get_parent().add_child(bike)
	dynamic_props.append(bike)
	
	var chassis = MeshInstance3D.new()
	var b_mesh = BoxMesh.new(); b_mesh.size = Vector3(0.6, 0.7, 2.1)
	chassis.mesh = b_mesh
	var b_mat = StandardMaterial3D.new(); b_mat.albedo_color = Color(0.08, 0.08, 0.1); b_mat.metallic = 0.9
	chassis.material_override = b_mat
	chassis.position = Vector3(0, 0.55, 0)
	bike.add_child(chassis)
	
	var tw = create_tween()
	tw.tween_property(bike, "position", Vector3(2.2, 0.6, 6.0), 1.3).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	
	var info = STAGE_INFO[3]
	if hud and hud.has_method("play_custom_cutscene"):
		hud.play_custom_cutscene(info["subtitles"], Callable(self, "_enable_player_camera"))

func _trigger_helicopter_3d_cutscene():
	if cutscene_cam:
		cutscene_cam.global_position = Vector3(8, 5.0, 4)
		cutscene_cam.look_at(Vector3(0, 2.0, -18), Vector3.UP)
		cutscene_cam.current = true
		
	var heli = Node3D.new()
	heli.position = Vector3(0, 14.0, -22)
	get_parent().add_child(heli)
	dynamic_props.append(heli)
	
	var body = MeshInstance3D.new()
	var h_mesh = BoxMesh.new(); h_mesh.size = Vector3(2.4, 1.8, 5.5)
	body.mesh = h_mesh
	var h_mat = StandardMaterial3D.new(); h_mat.albedo_color = Color(0.15, 0.16, 0.18); h_mat.metallic = 0.8
	body.material_override = h_mat
	heli.add_child(body)
	
	var tw = create_tween()
	tw.tween_property(heli, "position:y", 1.8, 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	
	var info = STAGE_INFO[7]
	if hud and hud.has_method("play_custom_cutscene"):
		hud.play_custom_cutscene(info["subtitles"], Callable(self, "_enable_player_camera"))

func _enable_player_camera():
	if cutscene_cam:
		cutscene_cam.current = false
	if player:
		var p_cam = player.get_node_or_null("CameraPivot/Camera3D")
		if p_cam:
			p_cam.current = true

func on_boss_defeated():
	if current_stage < 7:
		start_stage(current_stage + 1)
	else:
		if media:
			media.play_cutscene_clip("stage7_younes_finale", Callable(self, "_show_final_credits"))
		else:
			_show_final_credits()

func _show_final_credits():
	if hud:
		hud.visible = false
	if credits and credits.has_method("start_credits"):
		credits.start_credits()
