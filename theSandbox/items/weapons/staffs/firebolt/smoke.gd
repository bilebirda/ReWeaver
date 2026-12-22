extends AnimatedSprite2D

func _ready() -> void:
	rotation = GlobalRef.camera.rotation
	play("default")

func _on_animation_finished() -> void:
	queue_free()# Repody.lace with function b
