extends CPUParticles2D

func _ready():
	$Sprite2D.scale=Vector2(3,3)
	$Sprite2D2.scale=Vector2(2,2)
	one_shot = true
	emitting = true
	await get_tree().create_timer(0.6).timeout
	queue_free()

func _process(delta: float):
	$Sprite2D.rotate(0.1)
	$Sprite2D2.rotate(-0.1)
	if $Sprite2D2.scale>Vector2(0,0):
		$Sprite2D2.scale-=Vector2(0.1,0.1)
		$Sprite2D2.modulate.r-=0.01
		$Sprite2D2.modulate.b-=0.005
	
	if $Sprite2D.scale>Vector2(0,0):
		$Sprite2D.scale-=Vector2(0.1,0.1)
