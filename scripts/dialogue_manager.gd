extends CanvasLayer

@onready var panel: PanelContainer = $DialoguePanel
@onready var portrait_rect: TextureRect = $DialoguePanel/HBoxContainer/PortraitFrame/PortraitTexture
@onready var name_label: Label = $DialoguePanel/HBoxContainer/VBoxContainer/SpeakerName
@onready var text_label: RichTextLabel = $DialoguePanel/HBoxContainer/VBoxContainer/SubtitleText
@onready var voice_player: AudioStreamPlayer = $VoicePlayer

var dialogue_queue: Array = []
var is_playing: bool = false

func _ready():
	if panel:
		panel.visible = false

# فرمت هر دیالوگ: {"name": "محدثه", "portrait": "res://assets/portraits/mohaddeseh.png", "text": "...", "audio": "res://assets/audio/line1.ogg"}
func start_cutscene_dialogue(lines: Array) -> void:
	dialogue_queue = lines.duplicate()
	is_playing = true
	if panel:
		panel.visible = true
	_next_line()

func _next_line() -> void:
	if dialogue_queue.is_empty():
		is_playing = false
		if panel:
			panel.visible = false
		return
		
	var current = dialogue_queue.pop_front()
	if name_label:
		name_label.text = current.get("name", "")
	if text_label:
		text_label.text = current.get("text", "")
		
	var portrait_path = current.get("portrait", "")
	if portrait_path != "" and ResourceLoader.exists(portrait_path) and portrait_rect:
		portrait_rect.texture = load(portrait_path)
		
	var audio_path = current.get("audio", "")
	if audio_path != "" and ResourceLoader.exists(audio_path) and voice_player:
		voice_player.stream = load(audio_path)
		voice_player.play()
