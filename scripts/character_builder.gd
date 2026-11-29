extends Node3D

@export var character_name: String = "Mohaddeseh"
@export var portrait_path: String = "res://assets/portraits/mohaddeseh.jpg"
@export var tint_color: Color = Color(1.0, 1.0, 1.0)
@export var scale_factor: float = 1.0

var anim_player: AnimationPlayer
var model_instance: Node3D

func _ready():
	var model_path = "res://assets/models/soldier.glb"
	if ResourceLoader.exists(model_path):
		var scene = load(model_path) as PackedScene
		if scene:
			model_instance = scene.instantiate()
			model_instance.scale = Vector3.ONE * scale_factor
			model_instance.rotation_degrees = Vector3(0, 180, 0)
			add_child(model_instance)
			anim_player = _find_anim_player(model_instance)
			if anim_player and anim_player.has_animation("Idle"):
				anim_player.play("Idle")
			_apply_tint(model_instance, tint_color)

func play_anim(anim_name: String):
	if anim_player and anim_player.has_animation(anim_name):
		if anim_player.current_animation != anim_name:
			anim_player.play(anim_name)

func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for c in node.get_children():
		var res = _find_anim_player(c)
		if res:
			return res
	return null

func _apply_tint(node: Node, col: Color):
	if node is MeshInstance3D:
		var mat = node.get_active_material(0)
		if mat and mat is StandardMaterial3D:
			var dup = mat.duplicate()
			dup.albedo_color = col
			node.set_surface_override_material(0, dup)
	for c in node.get_children():
		_apply_tint(c, col)
