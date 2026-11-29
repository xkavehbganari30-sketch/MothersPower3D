extends CharacterBody3D

@export var enemy_name: String = "نگهبان"
@export var max_health: int = 90
@export var move_speed: float = 3.0
@export var damage: int = 12
@export var fire_cooldown: float = 1.6
@export var is_boss: bool = false

var current_health: int
var player: Node3D
var timer: float = 1.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

signal enemy_died(enemy_node, was_boss)

func _ready():
	current_health = max_health
	add_to_group("enemies")
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	if not player:
		player = get_tree().get_first_node_in_group("player")
		return

	var dist = global_position.distance_to(player.global_position)
	if dist < 28.0:
		look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)
		if dist > 4.5:
			var dir = (player.global_position - global_position).normalized()
			velocity.x = dir.x * move_speed
			velocity.z = dir.z * move_speed
		else:
			velocity.x = move_toward(velocity.x, 0, move_speed)
			velocity.z = move_toward(velocity.z, 0, move_speed)

		timer -= delta
		if timer <= 0.0 and dist < 20.0:
			timer = fire_cooldown
			if player.has_method("take_damage"):
				player.take_damage(damage)
	else:
		velocity.x = 0
		velocity.z = 0

	move_and_slide()

func take_damage(amount: int) -> void:
	current_health -= amount
	if current_health <= 0:
		emit_signal("enemy_died", self, is_boss)
		queue_free()
