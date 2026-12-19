extends Node2D

@export var status :StatusEffect
@onready var sprite :Sprite2D= $Sprite2D

var type :int= 0##0 > normal; 1 > buff; 2 > debuff
var tick :int= 0
var colorMod :float

func _ready():
	if !is_instance_valid(status):
		reload()
		queue_free()
		return
	type = status.type
	sprite.texture = status.icon
	$Label2.text = status.displayName + ": " + status.description

func _process(delta):
	tick+=1
	match type:
		0: #Normal
			pass
		1: #Debuff
			$Sprite2D/TypeDebuff.show()
			sprite.position.y = sin(tick*0.2)*1.5
			colorMod = 0.8+sin(tick*0.1)*0.2
			
			$Sprite2D/TypeDebuff.self_modulate.a = colorMod
			$Label.modulate.g = colorMod
			$Label.modulate.b = colorMod
			
		2: #Buff
			$Sprite2D/TypeBuff.show()
			sprite.position.y = cos(tick*0.05)
			colorMod = 0.8+sin(tick*0.1)*0.2
			
			$Sprite2D/TypeBuff.self_modulate.a = colorMod
			$Label.modulate.r = colorMod
			$Label.modulate.b = colorMod
	
	if !is_instance_valid(status):
		reload()
		queue_free()
		return
	
	if status.time < 60.0:
		$Label.text = str(int(status.time)) + "s"
	else:
		$Label.text = str(int(status.time)/60) + "m"
	
	if status.time <= 0.0:
		reload()
		queue_free()

func reload():
	get_parent().get_parent().updateStatus()

func _on_color_rect_mouse_entered():
	$Label2.show()
	match type:
		0:
			SoundManager.playSound("ui/normal",GlobalRef.player.global_position)
		1:
			SoundManager.playSound("ui/debuff",GlobalRef.player.global_position)
		2: 
			SoundManager.playSound("ui/buff",GlobalRef.player.global_position)


func _on_color_rect_mouse_exited():
	$Label2.hide()
