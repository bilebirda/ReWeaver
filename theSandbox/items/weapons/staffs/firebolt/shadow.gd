extends Sprite2D


func _ready():
	modulate.a = 1.0

func _process(delta: float):
	if modulate.a > 0.0:
		modulate.a -= 0.1
	else:
		queue_free()
