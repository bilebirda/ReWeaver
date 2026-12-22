extends CPUParticles2D

func _ready():
	one_shot=true
	emitting=true
	await get_tree().create_timer(1.0).timeout
	queue_free()
