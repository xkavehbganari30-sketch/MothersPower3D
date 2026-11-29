extends CanvasLayer

@export var player_path: NodePath
var player: Node

var health_bar: ProgressBar
var weapon_label: Label
var dialogue_box: PanelContainer
var speaker_label: Label
var subtitle_label: Label
var portrait_tex: TextureRect

var dialogue_lines: Array = []
var current_line_idx: int = 0

func _ready():
if player_path:
player = get_node_or_null(player_path)
_build_hud()
if player:
player.health_changed.connect(_on_health_changed)
player.weapon_switched.connect(_on_weapon_switched)

# تست سکانس افتتاحیه (پارک و بیمارستان)
start_opening_cutscene()

func _build_hud():
# نوار سلامتی و اطلاعات سلاح بالا سمت چپ
var top_vbox = VBoxContainer.new()
top_vbox.position = Vector2(24, 24)
add_child(top_vbox)

health_bar = ProgressBar.new()
health_bar.custom_minimum_size = Vector2(240, 24)
health_bar.value = 100
top_vbox.add_child(health_bar)

weapon_label = Label.new()
weapon_label.text = "سلاح: کلت کمری | تیر: 15"
top_vbox.add_child(weapon_label)

# نشانه وسط صفحه (Crosshair)
var crosshair = Label.new()
crosshair.text = "+"
crosshair.add_theme_font_size_override("font_size", 32)
crosshair.set_anchors_preset(Control.PRESET_CENTER)
add_child(crosshair)

# دکمه‌های حرکتی لمسی (پایین سمت چپ)
_create_move_btn("▲", Vector2(95, 490), Vector2(0, -1))
_create_move_btn("▼", Vector2(95, 610), Vector2(0, 1))
_create_move_btn("◄", Vector2(30, 550), Vector2(-1, 0))
_create_move_btn("►", Vector2(160, 550), Vector2(1, 0))

# دکمه‌های مبارزه لمسی (پایین سمت راست)
_create_action_btn("شلیک", Vector2(1100, 530), Vector2(120, 120), func(): if player: player.fire_weapon())
_create_action_btn("تغییر سلاح", Vector2(1100, 420), Vector2(120, 70), func(): if player: player.switch_weapon())
_create_action_btn("مشت و لگد", Vector2(960, 560), Vector2(115, 80), func(): if player: player.punch_kick_combo())
_create_action_btn("چاقو", Vector2(960, 460), Vector2(115, 80), func():
if player:
player.current_weapon = 3
player.fire_weapon()
)

# پنل زیرنویس سینمایی همراه با تصویر کوچک شخصیت گوینده
dialogue_box = PanelContainer.new()
dialogue_box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
dialogue_box.offset_left = 260
dialogue_box.offset_right = -260
dialogue_box.offset_top = -155
dialogue_box.offset_bottom = -20
add_child(dialogue_box)

var hbox = HBoxContainer.new()
hbox.add_theme_constant_override("separation", 16)
dialogue_box.add_child(hbox)

portrait_tex = TextureRect.new()
portrait_tex.custom_minimum_size = Vector2(96, 96)
portrait_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
portrait_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
hbox.add_child(portrait_tex)

var text_vbox = VBoxContainer.new()
text_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
hbox.add_child(text_vbox)

speaker_label = Label.new()
speaker_label.add_theme_font_size_override("font_size", 20)
speaker_label.add_theme_color_override("font_color", Color(1, 0.8, 0.2))
text_vbox.add_child(speaker_label)

subtitle_label = Label.new()
subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
subtitle_label.add_theme_font_size_override("font_size", 18)
text_vbox.add_child(subtitle_label)

var next_btn = Button.new()
next_btn.text = "ادامه ◄"
next_btn.pressed.connect(_advance_dialogue)
hbox.add_child(next_btn)

func _create_move_btn(txt: String, pos: Vector2, dir: Vector2):
var btn = Button.new()
btn.text = txt
btn.position = pos
btn.custom_minimum_size = Vector2(65, 65)
btn.button_down.connect(func(): if player: player.set_move_input(dir))
btn.button_up.connect(func(): if player: player.set_move_input(Vector2.ZERO))
add_child(btn)

func _create_action_btn(txt: String, pos: Vector2, sz: Vector2, callback: Callable):
var btn = Button.new()
btn.text = txt
btn.position = pos
btn.custom_minimum_size = sz
btn.pressed.connect(callback)
add_child(btn)

func _on_health_changed(val: int):
if health_bar:
health_bar.value = val

func _on_weapon_switched(w_name: String, ammo_cnt: int):
if weapon_label:
var ammo_txt = "نامحدود" if ammo_cnt < 0 else str(ammo_cnt)
weapon_label.text = "سلاح: %s | تیر: %s" % [w_name, ammo_txt]

func start_opening_cutscene():
dialogue_lines = [
{"name": "جواد (پارک)", "portrait": "res://assets/portraits/javad.png", "text": "آراد، رها! مواظب باشید زیاد دور نشید بابا..."},
{"name": "افراد یونس", "portrait": "res://assets/portraits/enemy.png", "text": "بچه‌ها رو بردارید! دستور یونس اینه، معطل نکنید!"},
{"name": "دکتر معراج (بیمارستان)", "portrait": "res://assets/portraits/meraj.png", "text": "محدثه خانم نگران نباشید، گلوله به نقاط حیاتی جواد نخورده، الان تحت مراقبته."},
{"name": "یونس (تماس تلفنی)", "portrait": "res://assets/portraits/younes.png", "text": "اگه آراد و رها رو سالم می‌خوای، مدارکی که دستت هست رو بیار... وگرنه دیگه رنگشون رو نمی‌بینی!"},
{"name": "محدثه", "portrait": "res://assets/portraits/mohaddeseh.png", "text": "قسم می‌خورم تک‌تک‌تون رو پیدا می‌کنم و بچه‌هام رو پس می‌گیرم!"}
]
current_line_idx = 0
_show_dialogue_line()

func _show_dialogue_line():
if current_line_idx >= dialogue_lines.size():
dialogue_box.visible = false
return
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
