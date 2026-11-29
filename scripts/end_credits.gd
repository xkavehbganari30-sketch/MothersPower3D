extends CanvasLayer

var credits_panel: ColorRect
var scroll_vbox: VBoxContainer
var is_rolling: bool = false

func _ready():
	credits_panel = ColorRect.new()
	credits_panel.color = Color(0.02, 0.02, 0.04, 0.96)
	credits_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	credits_panel.visible = false
	add_child(credits_panel)

	scroll_vbox = VBoxContainer.new()
	scroll_vbox.position = Vector2(240, 750)
	scroll_vbox.custom_minimum_size = Vector2(800, 1200)
	scroll_vbox.add_theme_constant_override("separation", 22)
	credits_panel.add_child(scroll_vbox)

	var entries = [
		{"role": "مادر مبارز (Mother's Power)", "name": "پایان فصل اول", "size": 36, "col": Color(1, 0.82, 0.2)},
		{"role": "طراح، نویسنده و کارگردان", "name": "محدثه و تیم سازنده", "size": 24, "col": Color(1, 1, 1)},
		{"role": "بازیگران و شخصیت‌های اصلی", "name": "", "size": 28, "col": Color(0.4, 0.85, 1.0)},
		{"role": "در نقش محدثه (قهرمان داستان)", "name": "محدثه", "size": 22, "col": Color(1, 1, 1)},
		{"role": "در نقش جواد", "name": "جواد", "size": 22, "col": Color(1, 1, 1)},
		{"role": "در نقش آراد و رها", "name": "آراد و رها", "size": 22, "col": Color(1, 1, 1)},
		{"role": "در نقش یونس (فرمانده شبکه)", "name": "یونس", "size": 22, "col": Color(1, 1, 1)},
		{"role": "در نقش میلاد (پشتیبانی تسلیحات)", "name": "میلاد", "size": 22, "col": Color(1, 1, 1)},
		{"role": "در نقش سوده (پناهگاه امن)", "name": "سوده", "size": 22, "col": Color(1, 1, 1)},
		{"role": "در نقش ابوالفضل (متخصص هک و امنیت)", "name": "ابوالفضل", "size": 22, "col": Color(1, 1, 1)},
		{"role": "فرماندهان مراحل ۱ تا ۶", "name": "معصوم • مهدیه • آسیه • حدیثه • ملیحه • محمد جواد", "size": 20, "col": Color(0.85, 0.85, 0.85)},
		{"role": "توسعه فنی، برنامه‌نویسی و موتور سه‌بعدی", "name": "Godot 4.4.1 Engine", "size": 20, "col": Color(0.7, 0.7, 0.7)},
		{"role": "", "name": "ادامه دارد ...", "size": 44, "col": Color(1.0, 0.78, 0.15)}
	]

	for item in entries:
		if item["role"] != "":
			var r_lbl = Label.new()
			r_lbl.text = item["role"]
			r_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			r_lbl.add_theme_font_size_override("font_size", item["size"] - 4)
			r_lbl.add_theme_color_override("font_color", Color(0.75, 0.75, 0.8))
			scroll_vbox.add_child(r_lbl)
		if item["name"] != "":
			var n_lbl = Label.new()
			n_lbl.text = item["name"]
			n_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			n_lbl.add_theme_font_size_override("font_size", item["size"])
			n_lbl.add_theme_color_override("font_color", item["col"])
			scroll_vbox.add_child(n_lbl)

func start_credits():
	credits_panel.visible = true
	scroll_vbox.position.y = 740
	is_rolling = true

func _process(delta: float):
	if is_rolling:
		if scroll_vbox.position.y > -620:
			scroll_vbox.position.y -= 55.0 * delta
		else:
			is_rolling = false
