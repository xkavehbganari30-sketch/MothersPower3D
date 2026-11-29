extends Node3D

@onready var cutscene_cam: Camera3D = $CutsceneCamera
@onready var javad: Node3D = $Javad
@onready var kid1: Node3D = $Kid_Arad
@onready var kid2: Node3D = $Kid_Raha
@onready var kidnapper1: Node3D = $Kidnapper1
@onready var kidnapper2: Node3D = $Kidnapper2

var active: bool = true
var stage: int = 0

func start_intro():
	active = true
	stage = 0
	if cutscene_cam:
		cutscene_cam.current = true

func set_stage(s: int):
	stage = s
	if stage == 2 and javad:
		# زخمی شدن جواد در پارک
		javad.rotation_degrees.x = -85
		javad.position.y = 0.3

func end_intro(player_cam: Camera3D):
	active = false
	if player_cam:
		player_cam.current = true

func _process(delta: float):
	if not active:
		return
	if stage == 0:
		# بازی بچه‌ها کنار جواد در پارک
		if kid1:
			kid1.position.x = -1.2 + sin(Time.get_ticks_msec() * 0.003) * 0.5
		if kid2:
			kid2.position.x = 1.2 - cos(Time.get_ticks_msec() * 0.003) * 0.5
	elif stage == 1:
		# نزدیک شدن افراد یونس به بچه‌ها
		if kidnapper1:
			kidnapper1.position = kidnapper1.position.move_toward(Vector3(-1.3, 0, -1.0), delta * 3.5)
		if kidnapper2:
			kidnapper2.position = kidnapper2.position.move_toward(Vector3(1.3, 0, -1.0), delta * 3.5)
	elif stage == 2:
		# ربودن بچه‌ها به سمت خودرو
		for n in [kid1, kid2, kidnapper1, kidnapper2]:
			if n:
				n.position.z -= delta * 4.5
