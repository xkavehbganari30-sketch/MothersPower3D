extends Node3D

@export var character_name: String = "Mohaddeseh"
@export var portrait_path: String = "res://assets/portraits/mohaddeseh.jpg"
@export var outfit_color: Color = Color(0.18, 0.22, 0.28)
@export var accent_color: Color = Color(0.65, 0.15, 0.25)
@export var is_boss: bool = false
@export var character_scale: float = 1.0
@export var has_weapon: bool = true

func _ready():
	var s = 1.18 if is_boss else character_scale
	var root = Node3D.new()
	root.scale = Vector3(s, s, s)
	add_child(root)

	var body_mat = StandardMaterial3D.new()
	body_mat.albedo_color = outfit_color
	var leg_mat = StandardMaterial3D.new()
	leg_mat.albedo_color = Color(0.12, 0.12, 0.15)
	var skin_mat = StandardMaterial3D.new()
	skin_mat.albedo_color = Color(0.85, 0.68, 0.55)
	var acc_mat = StandardMaterial3D.new()
	acc_mat.albedo_color = accent_color

	# تنه و دستمال گردن
	root.add_child(_make_box(Vector3(0.46, 0.62, 0.26), Vector3(0, 1.15, 0), body_mat))
	root.add_child(_make_box(Vector3(0.48, 0.12, 0.28), Vector3(0, 1.42, 0), acc_mat))

	# پاها
	root.add_child(_make_box(Vector3(0.16, 0.78, 0.18), Vector3(-0.13, 0.42, 0), leg_mat))
	root.add_child(_make_box(Vector3(0.16, 0.78, 0.18), Vector3(0.13, 0.42, 0), leg_mat))

	# دست‌ها
	root.add_child(_make_box(Vector3(0.13, 0.56, 0.14), Vector3(-0.32, 1.15, 0), body_mat))
	if has_weapon:
		root.add_child(_make_box(Vector3(0.13, 0.14, 0.52), Vector3(0.32, 1.28, -0.18), body_mat))
		var gun_mat = StandardMaterial3D.new()
		gun_mat.albedo_color = Color(0.1, 0.1, 0.12)
		gun_mat.metallic = 0.8
		root.add_child(_make_box(Vector3(0.06, 0.09, 0.55), Vector3(0.32, 1.28, -0.45), gun_mat))
	else:
		root.add_child(_make_box(Vector3(0.13, 0.56, 0.14), Vector3(0.32, 1.15, 0), body_mat))

	# سر و چهره
	var head = MeshInstance3D.new()
	var h_mesh = SphereMesh.new()
	h_mesh.radius = 0.16
	head.mesh = h_mesh
	head.material_override = skin_mat
	head.position = Vector3(0, 1.65, 0)
	root.add_child(head)

	if ResourceLoader.exists(portrait_path):
		var face = MeshInstance3D.new()
		var quad = QuadMesh.new()
		quad.size = Vector2(0.24, 0.26)
		face.mesh = quad
		face.position = Vector3(0, 1.65, -0.165)
		face.rotation_degrees = Vector3(0, 180, 0)
		var f_mat = StandardMaterial3D.new()
		f_mat.albedo_texture = load(portrait_path)
		face.material_override = f_mat
		root.add_child(face)

func _make_box(sz: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var m = MeshInstance3D.new()
	var b = BoxMesh.new()
	b.size = sz
	m.mesh = b
	m.material_override = mat
	m.position = pos
	return m
