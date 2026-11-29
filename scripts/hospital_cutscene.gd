extends Node3D

@onready var hospital_cam: Camera3D = $HospitalCamera

func activate():
	if hospital_cam:
		hospital_cam.current = true
