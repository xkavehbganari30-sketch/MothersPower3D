extends CanvasLayer

var video_player: VideoStreamPlayer
var skip_btn: Button
var bgm_player: AudioStreamPlayer
var on_video_finished_cb: Callable

func _ready():
	bgm_player = AudioStreamPlayer.new()
	add_child(bgm_player)
	
	video_player = VideoStreamPlayer.new()
	video_player.set_anchors_preset(Control.PRESET_FULL_RECT)
	video_player.expand = true
	video_player.visible = false
	video_player.finished.connect(_end_video)
	add_child(video_player)
	
	skip_btn = Button.new()
	skip_btn.text = "رد کردن ویدیو ◄"
	skip_btn.position = Vector2(1060, 30)
	skip_btn.custom_minimum_size = Vector2(180, 60)
	skip_btn.add_theme_font_size_override("font_size", 20)
	skip_btn.visible = false
	skip_btn.pressed.connect(_end_video)
	add_child(skip_btn)

func play_stage_music(stage_num: int):
	var custom_ogg = "res://assets/music/stage_%d.ogg" % stage_num
	var custom_mp3 = "res://assets/music/stage_%d.mp3" % stage_num
	var fallback = "res://assets/audio/action_bgm.wav"
	
	var target = ""
	if ResourceLoader.exists(custom_ogg):
		target = custom_ogg
	elif ResourceLoader.exists(custom_mp3):
		target = custom_mp3
	elif ResourceLoader.exists(fallback):
		target = fallback
		
	if target != "":
		bgm_player.stream = load(target)
		bgm_player.volume_db = -6.0
		bgm_player.play()
		if not bgm_player.finished.is_connected(_loop_bgm):
			bgm_player.finished.connect(_loop_bgm)

func _loop_bgm():
	if bgm_player.stream:
		bgm_player.play()

func play_cutscene_clip(clip_name: String, callback: Callable):
	on_video_finished_cb = callback
	var path = "res://assets/videos/%s.ogv" % clip_name
	if ResourceLoader.exists(path):
		var stream = load(path)
		if stream:
			video_player.stream = stream
			video_player.visible = true
			skip_btn.visible = true
			video_player.play()
			return
	# اگر هنوز کلیپ توسط شما قرار داده نشده باشد، مستقیم وارد بازی می‌شود
	if on_video_finished_cb.is_valid():
		on_video_finished_cb.call()

func _end_video():
	video_player.stop()
	video_player.visible = false
	skip_btn.visible = false
	if on_video_finished_cb.is_valid():
		on_video_finished_cb.call()
