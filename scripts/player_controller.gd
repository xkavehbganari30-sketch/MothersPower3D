extends CharacterBody3D

@export var move_speed: float = 6.0
@export var mouse_sensitivity: float = 0.005
@export var max_health: int = 100

var current_health: int = 100
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var move_vector: Vector2 = Vector2.ZERO
var look_touch_index: int = -1

enum WeaponType { PISTOL, RIFLE, SHOTGUN, KNIFE }
var current_weapon: WeaponType = WeaponType.PISTOL
var ammo = {
WeaponType.PISTOL: 15,
WeaponType.RIFLE: 30,
WeaponType.SHOTGUN: 8,
WeaponType.KNIFE: -1
}

@onready var camera_pivot: Node3D = $CameraPivot
@onready var raycast: RayCast3D = $CameraPivot/Camera3D/AimRay
@onready var muzzle_flash: OmniLight3D = $MuzzleFlash

signal health_changed(new_health)
signal weapon_switched(weapon_name, ammo_count)

func _ready():
current_health = max_health
if muzzle_flash:
muzzle_flash.visible = false

func _unhandled_input(event: InputEvent) -> void:
# چرخش دوربین با کشیدن انگشت در نیمه راست صفحه
if event is InputEventScreenTouch:
if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.45:
look_touch_index = event.index
elif not event.pressed and event.index == look_touch_index:
look_touch_index = -1
elif event is InputEventScreenDrag and event.index == look_touch_index:
rotate_y(-event.relative.x * mouse_sensitivity)
if camera_pivot:
camera_pivot.rotate_x(-event.relative.y * mouse_sensitivity)
camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-45), deg_to_rad(60))

func set_move_input(vec: Vector2) -> void:
move_vector = vec

func _physics_process(delta: float) -> void:
if not is_on_floor():
velocity.y -= gravity * delta

var input_dir := move_vector
if input_dir == Vector2.ZERO:
input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

if direction:
velocity.x = direction.x * move_speed
velocity.z = direction.z * move_speed
else:
velocity.x = move_toward(velocity.x, 0, move_speed)
velocity.z = move_toward(velocity.z, 0, move_speed)

move_and_slide()

func switch_weapon() -> void:
current_weapon = ((current_weapon + 1) % 4) as WeaponType
var w_names = ["کلت کمری", "کلاشینکف AK-47", "شاتگان", "چاقوی تاکتیکال"]
emit_signal("weapon_switched", w_names[current_weapon], ammo[current_weapon])

func fire_weapon() -> void:
if current_weapon == WeaponType.KNIFE:
melee_attack(45, 2.5)
return
if ammo[current_weapon] <= 0:
ammo[current_weapon] = 30 # ریلود خودکار فعلی
emit_signal("weapon_switched", "ریلود شد", ammo[current_weapon])
return

ammo[current_weapon] -= 1
trigger_muzzle_flash()
var w_names = ["کلت کمری", "کلاشینکف AK-47", "شاتگان", "چاقوی تاکتیکال"]
emit_signal("weapon_switched", w_names[current_weapon], ammo[current_weapon])

if raycast and raycast.is_colliding():
var target = raycast.get_collider()
if target and target.has_method("take_damage"):
var dmg = 25 if current_weapon == WeaponType.PISTOL else (35 if current_weapon == WeaponType.RIFLE else 70)
target.take_damage(dmg)

func punch_kick_combo() -> void:
melee_attack(30, 2.0)

func melee_attack(damage: int, reach: float) -> void:
if raycast and raycast.is_colliding():
var dist = global_position.distance_to(raycast.get_collision_point())
if dist <= reach:
var target = raycast.get_collider()
if target and target.has_method("take_damage"):
target.take_damage(damage)

func trigger_muzzle_flash() -> void:
if muzzle_flash:
muzzle_flash.visible = true
await get_tree().create_timer(0.06).timeout
muzzle_flash.visible = false

func take_damage(amount: int) -> void:
current_health = max(0, current_health - amount)
emit_signal("health_changed", current_health)
if current_health == 0:
get_tree().reload_current_scene()
