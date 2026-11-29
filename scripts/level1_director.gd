extends Node3D

@onready var hud = get_node_or_null("../HUD")
@onready var player = get_node_or_null("../Player")
@onready var camera_cutscene: Camera3D = get_node_or_null("../CutsceneCamera")
var bgm_player: AudioStreamPlayer

func _ready():
	bgm_player = AudioStreamPlayer.new()
	add_child(bgm_player)
	if ResourceLoader.exists("res://assets/audio/action_bgm.wav"):
		bgm_player.stream = load("res://assets/audio/action_bgm.wav")
		bgm_player.volume_db = -10.0
		bgm_player.play()
		bgm_player.finished.connect(func(): bgm_player.play())
	
	if camera_cutscene:
		camera_cutscene.current = true
	
	var lines = [
		{
			"name": "سکانس ۱ (پارک): جواد",
			"portrait": "res://assets/portraits/javad.jpg",
			"voice": "res://assets/audio/voices/v1_javad.mp3",
			"text": "آراد جان، رها جان، مواظب باشید بابا، زیاد از من دور نشید.",
			"cam_pos": Vector3(24, 2.5, 14),
			"cam_look": Vector3(20, 1.2, 8)
		},
		{
			"name": "افراد مسلح یونس",
			"portrait": "res://assets/portraits/younes.jpg",
			"voice": "res://assets/audio/voices/v2_thug.mp3",
			"text": "تکون نخور! بچه‌ها رو بندازید تو ماشین! زود باشید!",
			"cam_pos": Vector3(17, 2.2, 12),
			"cam_look": Vector3(21, 1.3, 8)
		},
		{
			"name": "آراد و رها",
			"portrait": "res://assets/portraits/kids.jpg",
			"voice": "res://assets/audio/voices/v3_kids.mp3",
			"text": "بابا! کمک! بابا نذار ما رو ببرن!",
			"cam_pos": Vector3(22, 1.8, 11),
			"cam_look": Vector3(20.5, 0.9, 8)
		},
		{
			"name": "سکانس ۲ (بیمارستان): دکتر معراج",
			"portrait": "res://assets/portraits/javad.jpg",
			"voice": "res://assets/audio/voices/v4_meraj.mp3",
			"text": "محدثه خانم خونسرد باشید، گلوله رو خارج کردیم و حال جواد رو به بهبوده.",
			"cam_pos": Vector3(-18, 2.6, 13),
			"cam_look": Vector3(-22, 1.2, 8)
		},
		{
			"name": "یونس (تماس تلفنی)",
			"portrait": "res://assets/portraits/younes.jpg",
			"voice": "res://assets/audio/voices/v5_younes.mp3",
			"text": "الو محدثه خانم، اگه آراد و رها رو سالم می‌خوای مدارک رو بیار، وگرنه دیگه نمی‌بینیشون!",
			"cam_pos": Vector3(-20, 2.1, 11),
			"cam_look": Vector3(-22, 1.4, 8)
		},
		{
			"name": "محدثه",
			"portrait": "res://assets/portraits/mohaddeseh.jpg",
			"voice": "res://assets/audio/voices/v6_mohaddeseh.mp3",
			"text": "قسم می‌خورم تک‌تکتون رو پیدا می‌کنم و بچه‌هام رو پس می‌گیرم یونس!",
			"cam_pos": Vector3(-21, 2.0, 10.5),
			"cam_look": Vector3(-22, 1.5, 8)
		},
		{
			"name": "سکانس ۳ (مخفیگاه): میلاد",
			"portrait": "res://assets/portraits/milad.jpg",
			"voice": "res://assets/audio/voices/v7_milad.mp3",
			"text": "خواهر این کلاشینکف و کلت صداخفه‌کن رو بگیر. پایگاه اولشون دست معصومه، مراقب باش.",
			"cam_pos": Vector3(2.8, 2.2, 8.5),
			"cam_look": Vector3(0, 1.4, 5)
		}
	]
	
	if hud and hud.has_method("play_custom_cutscene"):
		hud.play_custom_cutscene(lines, Callable(self, "_on_intro_finished"))
	else:
		_on_intro_finished()

func _on_intro_finished():
	if camera_cutscene:
		camera_cutscene.current = false
	if player:
		var p_cam = player.get_node_or_null("CameraPivot/Camera3D")
		if p_cam:
			p_cam.current = true
