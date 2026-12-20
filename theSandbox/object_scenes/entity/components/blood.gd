extends CPUParticles2D

@export var splash:bool=false

func _ready() -> void:
	
	gravity = GlobalRef.getVectorFromCameraRotation()*100
	one_shot = true
	emitting = true
	$AnimatedSprite2D.visible=splash
	$AnimatedSprite2D.rotation=randi()%360
	$AnimatedSprite2D.play("default")
	

func _process(delta: float) -> void:
	var tick = 0
	tick += delta
	
	if tick >= 2.0:
		queue_free()
