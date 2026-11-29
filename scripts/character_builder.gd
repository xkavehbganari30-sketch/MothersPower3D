extends Node3D
@export var character_name: String = "Mohaddeseh"
@export var portrait_path: String = "res://assets/portraits/mohaddeseh.jpg"
@export var outfit_color: Color = Color(0.18, 0.22, 0.28)
@export var accent_color: Color = Color(0.65, 0.15, 0.25)
func _ready():
var root = Node3D.new()
add_child(root)
var body_mat = StandardMaterial3D.new()
body_mat.albedo_color = outfit_color
var torso = MeshInstance3D.new()
var t_mesh = BoxMesh.new()
t_mesh.size = Vector3(0.46, 0.62, 0.26)
torso.mesh = t_mesh
torso.material_override = body_mat
torso.position = Vector3(0, 1.15, 0)
root.add_child(torso)
var head = MeshInstance3D.new()
var h_mesh = SphereMesh.new()
h_mesh.radius = 0.14
head.mesh = h_mesh
head.position = Vector3(0, 1.62, 0)
root.add_child(head)
if ResourceLoader.exists(portrait_path):
var face = MeshInstance3D.new()
var quad = QuadMesh.new()
quad.size = Vector2(0.24, 0.26)
face.mesh = quad
face.position = Vector3(0, 1.62, -0.145)
face.rotation_degrees = Vector3(0, 180, 0)
var f_mat = StandardMaterial3D.new()
f_mat.albedo_texture = load(portrait_path)
face.material_override = f_mat
root.add_child(face)
