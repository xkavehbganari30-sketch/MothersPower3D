extends Node
var sfx_player: AudioStreamPlayer
func _ready():
	sfx_player = AudioStreamPlayer.new()
	add_child(sfx_player)
func play_gunshot(weapon_type: int):
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = 22050
	gen.buffer_length = 0.2
	sfx_player.stream = gen
	sfx_player.play()
