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
		bgm_player.volume_db = -8.0
		bgm_player.play()
		bgm_player.finished.connect(func(): bgm_player.play())
	
	if camera_cutscene:
		camera_cutscene.current = true
	
	var lines = [
		{"name": "سکانس ۱ - پارک: جواد", "portrait": "res://assets/portraits/javad.jpg", "text": "آراد جان، رها جان، مواظب باشید بابا... الان مامان محدثه هم میاد دنبالمون."},
		{"name": "افراد مسلح یونس", "portrait": "res://assets/portraits/younes.jpg", "text": "تکون نخور! بچه‌ها رو بندازید تو ماشین! زود باشید!"},
		{"name": "آراد و رها", "portrait": "res://assets/portraits/kids.jpg", "text": "بابا! کمک! بابا نذار ما رو ببرن!"},
		{"name": "سکانس ۲ - بیمارستان: دکتر معراج", "portrait": "res://assets/portraits/javad.jpg", "text": "محدثه خانم خونسرد باشید، گلوله رو خارج کردیم. جواد زنده می‌مونه ولی باید استراحت کنه."},
		{"name": "تماس تلفنی از یونس", "portrait": "res://assets/portraits/younes.jpg", "text": "الو محدثه خانم... آراد و رها پیش من جاشون امنه، تا وقتی که مدارک رو سالم تحویلم بدی!"},
		{"name": "محدثه", "portrait": "res://assets/portraits/mohaddeseh.jpg", "text": "اگه تار مویی از سر بچه‌هام کم بشه، زنده نمی‌ذارمت یونس!"},
		{"name": "سکانس ۳ - مخفیگاه: میلاد", "portrait": "res://assets/portraits/milad.jpg", "text": "خواهر، این کلاشینکف و کلت صداخفه‌کن رو بگیر. اولین پایگاهشون تو انبار متروکه جنوب شهره؛ فرمانده‌شون «معصوم» اونجاست."},
		{"name": "محدثه (شروع مرحله ۱)", "portrait": "res://assets/portraits/mohaddeseh.jpg", "text": "نگهبان‌ها و معصوم رو از پا درمیارم تا سرنخ بعدی رو پیدا کنم!"}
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
