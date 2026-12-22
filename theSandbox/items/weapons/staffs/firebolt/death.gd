extends AnimatedSprite2D


func _ready():
	play("default")
	$Death.play("default")

func _process(delta: float):
	#scale += Vector2(0.05,0.05)
	if modulate.a > 0.0:
		modulate.a -= 0.05

func _on_animation_finished() -> void:
	queue_free()
