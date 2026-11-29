extends CharacterBody3D

@export var move_speed: float = 7.0
@export var mouse_sensitivity: float = 0.0045
@export var max_health: int = 100

var current_health: int = 100
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var move_vector: Vector2 = Vector2.ZERO
var look_touch_index: int = -1
var bob_timer: float = 0.0

enum WeaponType { PISTOL, RIFLE, SHOTGUN, KNIFE }
var current_weapon: WeaponType = WeaponType.RIFLE
var ammo = {
	WeaponType.PISTOL: 15,
	WeaponType.RIFLE: 30,
	WeaponType.SHOTGUN: 8,
	WeaponType.KNIFE: -1
}

@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/Camera3D
@onready var raycast: RayCast3D = $CameraPivot/Camera3D/AimRay
@onready var muzzle_flash: OmniLight3D = $CameraPivot/Camera3D/MuzzleFlash

var weapon_rig: Node3D
var gun_meshes: Array = []
var sfx_player: AudioStreamPlayer

signal health_changed(new_health)
signal weapon_switched(weapon_name, ammo_count)

func _ready():
	current_health = max_health
	if muzzle_flash:
		muzzle_flash.visible = false
	sfx_player = AudioStreamPlayer.new()
	add_child(sfx_player)
	_build_first_person_hands_and_weapons()
	_update_visible_weapon()

func _build_first_person_hands_and_weapons():
	weapon_rig = Node3D.new()
	weapon_rig.position = Vector3(0.26, -0.24, -0.45)
	camera.add_child(weapon_rig)

	var skin_mat = StandardMaterial3D.new()
	skin_mat.albedo_color = Color(0.86, 0.70, 0.60)
	var sleeve_mat = StandardMaterial3D.new()
	sleeve_mat.albedo_color = Color(0.45, 0.10, 0.18) # آستین لباس بلوچی محدثه
	var metal_dark = StandardMaterial3D.new()
	metal_dark.albedo_color = Color(0.12, 0.12, 0.14)
	metal_dark.metallic = 0.88
	metal_dark.roughness = 0.25
	var wood_mat = StandardMaterial3D.new()
	wood_mat.albedo_color = Color(0.42, 0.22, 0.10)

	# دست و ساعد راست محدثه
	var right_arm = MeshInstance3D.new()
	var arm_m = BoxMesh.new()
	arm_m.size = Vector3(0.08, 0.08, 0.42)
	right_arm.mesh = arm_m
	right_arm.material_override = sleeve_mat
	right_arm.position = Vector3(0.02, -0.05, 0.22)
	weapon_rig.add_child(right_arm)

	# ۱. مدل کلت صداخفه‌کن
	var pistol = Node3D.new()
	var p_body = MeshInstance3D.new()
	var pb_m = BoxMesh.new(); pb_m.size = Vector3(0.04, 0.07, 0.22)
	p_body.mesh = pb_m; p_body.material_override = metal_dark
	pistol.add_child(p_body)
	var silencer = MeshInstance3D.new()
	var s_m = CylinderMesh.new(); s_m.top_radius = 0.018; s_m.bottom_radius = 0.018; s_m.height = 0.16
	silencer.mesh = s_m; silencer.material_override = metal_dark
	silencer.rotation_degrees = Vector3(90, 0, 0); silencer.position = Vector3(0, 0.015, -0.18)
	pistol.add_child(silencer)
	weapon_rig.add_child(pistol)
	gun_meshes.append(pistol)

	# ۲. مدل کلاشینکف AK-47
	var rifle = Node3D.new()
	var r_body = MeshInstance3D.new()
	var rb_m = BoxMesh.new(); rb_m.size = Vector3(0.05, 0.09, 0.55)
	r_body.mesh = rb_m; r_body.material_override = metal_dark
	rifle.add_child(r_body)
	var r_stock = MeshInstance3D.new()
	var rs_m = BoxMesh.new(); rs_m.size = Vector3(0.045, 0.08, 0.25)
	r_stock.mesh = rs_m; r_stock.material_override = wood_mat
	r_stock.position = Vector3(0, -0.01, 0.35)
	rifle.add_child(r_stock)
	var r_mag = MeshInstance3D.new()
	var rm_m = BoxMesh.new(); rm_m.size = Vector3(0.04, 0.16, 0.07)
	r_mag.mesh = rm_m; r_mag.material_override = metal_dark
	r_mag.position = Vector3(0, -0.1, -0.05); r_mag.rotation_degrees = Vector3(18, 0, 0)
	rifle.add_child(r_mag)
	weapon_rig.add_child(rifle)
	gun_meshes.append(rifle)

	# ۳. مدل شاتگان سنگین
	var shotgun = Node3D.new()
	var sg_barrel = MeshInstance3D.new()
	var sgb_m = CylinderMesh.new(); sgb_m.top_radius = 0.024; sgb_m.bottom_radius = 0.024; sgb_m.height = 0.65
	sg_barrel.mesh = sgb_m; sg_barrel.material_override = metal_dark
	sg_barrel.rotation_degrees = Vector3(90, 0, 0); sg_barrel.position = Vector3(0, 0.02, -0.1)
	shotgun.add_child(sg_barrel)
	var sg_pump = MeshInstance3D.new()
	var sgp_m = BoxMesh.new(); sgp_m.size = Vector3(0.06, 0.06, 0.22)
	sg_pump.mesh = sgp_m; sg_pump.material_override = wood_mat
	sg_pump.position = Vector3(0, -0.01, -0.15)
	shotgun.add_child(sg_pump)
	weapon_rig.add_child(shotgun)
	gun_meshes.append(shotgun)

	# ۴. مدل چاقوی تاکتیکال
	var knife = Node3D.new()
	var blade = MeshInstance3D.new()
	var bl_m = BoxMesh.new(); bl_m.size = Vector3(0.012, 0.035, 0.24)
	blade.mesh = bl_m
	var chrome = StandardMaterial3D.new(); chrome.albedo_color = Color(0.85, 0.88, 0.92); chrome.metallic = 0.95; chrome.roughness = 0.1
	blade.material_override = chrome
	blade.position = Vector3(0, 0, -0.12)
	knife.add_child(blade)
	weapon_rig.add_child(knife)
	gun_meshes.append(knife)

func _update_visible_weapon():
	for i in range(gun_meshes.size()):
		gun_meshes[i].visible = (i == current_weapon)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.42:
			look_touch_index = event.index
		elif not event.pressed and event.index == look_touch_index:
			look_touch_index = -1
	elif event is InputEventScreenDrag and event.index == look_touch_index:
		rotate_y(-event.relative.x * mouse_sensitivity)
		if camera_pivot:
			camera_pivot.rotate_x(-event.relative.y * mouse_sensitivity)
			camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-65), deg_to_rad(70))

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
		bob_timer += delta * 12.0
		if weapon_rig:
			weapon_rig.position.y = -0.24 + sin(bob_timer) * 0.015
			weapon_rig.position.x = 0.26 + cos(bob_timer * 0.5) * 0.012
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed)
		velocity.z = move_toward(velocity.z, 0, move_speed)

	move_and_slide()

func switch_weapon() -> void:
	current_weapon = ((current_weapon + 1) % 4) as WeaponType
	_update_visible_weapon()
	var w_names = ["کلت صداخفه‌کن", "کلاشینکف AK-47", "شاتگان سنگین", "چاقوی تاکتیکال"]
	emit_signal("weapon_switched", w_names[current_weapon], ammo[current_weapon])

func fire_weapon() -> void:
	if current_weapon == WeaponType.KNIFE:
		_animate_recoil(true)
		melee_attack(65, 3.0)
		return
	if ammo[current_weapon] <= 0:
		ammo[current_weapon] = 30
		emit_signal("weapon_switched", "خشاب تعویض شد", ammo[current_weapon])
		return
		
	ammo[current_weapon] -= 1
	_animate_recoil(false)
	trigger_muzzle_flash()
	_play_sfx("res://assets/audio/gun_rifle.wav")
	
	var w_names = ["کلت صداخفه‌کن", "کلاشینکف AK-47", "شاتگان سنگین", "چاقوی تاکتیکال"]
	emit_signal("weapon_switched", w_names[current_weapon], ammo[current_weapon])
	
	if raycast and raycast.is_colliding():
		var target = raycast.get_collider()
		if target and target.has_method("take_damage"):
			var dmg = 35 if current_weapon == WeaponType.PISTOL else (50 if current_weapon == WeaponType.RIFLE else 95)
			target.take_damage(dmg)

func punch_kick_combo() -> void:
	_animate_recoil(true)
	melee_attack(45, 2.6)

func _animate_recoil(is_melee: bool):
	if not weapon_rig:
		return
	var tw = create_tween()
	if is_melee:
		tw.tween_property(weapon_rig, "position:z", -0.68, 0.08)
		tw.tween_property(weapon_rig, "position:z", -0.45, 0.12)
	else:
		tw.tween_property(weapon_rig, "position:z", -0.36, 0.05)
		tw.tween_property(weapon_rig, "rotation_degrees:x", 8.0, 0.05)
		tw.tween_property(weapon_rig, "position:z", -0.45, 0.1)
		tw.tween_property(weapon_rig, "rotation_degrees:x", 0.0, 0.1)

func melee_attack(damage: int, reach: float) -> void:
	_play_sfx("res://assets/audio/melee.wav")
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

func _play_sfx(path: String):
	if ResourceLoader.exists(path) and sfx_player:
		sfx_player.stream = load(path)
		sfx_player.play()

func take_damage(amount: int) -> void:
	current_health = max(0, current_health - amount)
	emit_signal("health_changed", current_health)
	if current_health == 0:
		get_tree().reload_current_scene()
