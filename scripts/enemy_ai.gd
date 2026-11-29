extends CharacterBody3D

@export var enemy_name: String = "معصوم (غول مرحله ۱)"
@export var max_health: int = 200
@export var move_speed: float = 3.2
@export var attack_range: float = 12.0

var current_health: int = 200
var player: Node3D

func _ready():
current_health = max_health
player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
if not player:
return
var dist = global_position.distance_to(player.global_position)
if dist < 25.0 and dist > 2.0:
var dir = (player.global_position - global_position).normalized()
dir.y = 0
velocity.x = dir.x * move_speed
velocity.z = dir.z * move_speed
look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)
move_and_slide()

func take_damage(amount: int) -> void:
current_health -= amount
if current_health <= 0:
queue_free()
