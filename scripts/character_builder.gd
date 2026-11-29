extends Node3D

@export var character_name: String = "Mohaddeseh"
@export var portrait_path: String = "res://assets/portraits/mohaddeseh.jpg"
@export var outfit_color: Color = Color(0.15, 0.18, 0.24)
@export var is_baloch_female: bool = false
@export var has_weapon: bool = true
@export var scale_factor: float = 1.0

var anim_player: AnimationPlayer
var model_instance: Node3D

func _ready():
	scale = Vector3.ONE * scale_factor
	var model_path = "res://assets/models/human_rig.glb"
	if ResourceLoader.exists(model_path):
		var scene = load(model_path) as PackedScene
		if scene:
			model_instance = scene.instantiate()
			model_instance.rotation_degrees = Vector3(0, 180, 0)
			add_child(model_instance)
			anim_player = _find_anim_player(model_instance)
			if anim_player:
				var anims = anim_player.get_animation_list()
				if "idle" in anims:
					anim_player.play("idle")
				elif anims.size() > 0:
					anim_player.play(anims[0])
			_style_character(model_instance)

	# اضافه کردن سر و چهره واقعی شخصیت از روی عکس ارسالی
	_attach_real_face()

func _attach_real_face():
	var head_holder = Node3D.new()
	head_holder.position = Vector3(0, 1.58, 0)
	add_child(head_holder)

	# شال/روسری بلوچی برای محدثه یا سوده
	if is_baloch_female:
		var scarf = MeshInstance3D.new()
		var s_mesh = SphereMesh.new()
		s_mesh.radius = 0.165
		s_mesh.height = 0.34
		scarf.mesh = s_mesh
		var s_mat = StandardMaterial3D.new()
		s_mat.albedo_color = Color(0.55, 0.08, 0.18) # شال زرشکی بلوچی
		scarf.material_override = s_mat
		head_holder.add_child(scarf)

	# صفحه چهره واقعی با نورپردازی طبیعی
	if ResourceLoader.exists(portrait_path):
		var face_mesh_inst = MeshInstance3D.new()
		var quad = QuadMesh.new()
		quad.size = Vector2(0.26, 0.30)
		face_mesh_inst.mesh = quad
		face_mesh_inst.position = Vector3(0, 0.02, -0.15)
		face_mesh_inst.rotation_degrees = Vector3(0, 180, 0)
		var face_mat = StandardMaterial3D.new()
		face_mat.albedo_texture = load(portrait_path)
		face_mat.roughness = 0.45
		face_mesh_inst.material_override = face_mat
		head_holder.add_child(face_mesh_inst)

	# سلاح واقعی در دست شخصیت
	if has_weapon:
		var gun = MeshInstance3D.new()
		var g_mesh = BoxMesh.new()
		g_mesh.size = Vector3(0.05, 0.11, 0.62)
		gun.mesh = g_mesh
		var g_mat = StandardMaterial3D.new()
		g_mat.albedo_color = Color(0.08, 0.08, 0.1)
		g_mat.metallic = 0.9
		g_mat.roughness = 0.2
		gun.material_override = g_mat
		gun.position = Vector3(0.28, 1.12, -0.38)
		add_child(gun)

func play_anim(anim_name: String):
	if not anim_player:
		return
	var target = anim_name.to_lower()
	for a in anim_player.get_animation_list():
		if target in a.to_lower():
			if anim_player.current_animation != a:
				anim_player.play(a)
			return

func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for c in node.get_children():
		var res = _find_anim_player(c)
		if res:
			return res
	return null

func _style_character(node: Node):
	if node is MeshInstance3D:
		var mat = StandardMaterial3D.new()
		mat.albedo_color = outfit_color
		mat.roughness = 0.6
		node.set_surface_override_material(0, mat)
	for c in node.get_children():
		_style_character(c)
