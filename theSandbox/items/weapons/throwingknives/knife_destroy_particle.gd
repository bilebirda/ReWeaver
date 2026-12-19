extends CPUParticles2D

func _ready():
	gravity = GlobalRef.getVectorFromCameraRotation()*100
	one_shot = true
	emitting = true
func _process(delta: float):
	var tick = 0
	tick += delta
	
	if tick >= 1.2:
		queue_free()
