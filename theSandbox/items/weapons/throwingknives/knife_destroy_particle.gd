extends CPUParticles2D

func _ready():
	#global_rotation = GlobalRef.camera.rotation
	one_shot = true
	emitting = true
func _process(delta: float):
	global_rotation = GlobalRef.camera.rotation
	var tick = 0
	tick += delta
	
	if tick >= 1.2:
		queue_free()
