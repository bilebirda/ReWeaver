extends Sprite2D
var animTick:int=0
@export_category("Color")
@export var color :Color= Color(1.0, 1.0, 1.0)
@export var alpha :float= 0.5
@export var intencity :float= 0.1
@export var freakuency :float= 0.1
@export_category("Scale")
@export var XSize :float= 1.0
@export var XIntencity :float= 0.1
@export var XFrequency :float= 0.1
@export var YSize :float= 1.0
@export var YIntencity :float= 0.1
@export var YFrequency :float= 0.1

func _ready() -> void:
	modulate=color
func _process(delta: float) -> void:
	modulate.a=alpha+sin(animTick*freakuency)*intencity
	
	scale.x=XSize+sin(animTick*XFrequency)*XIntencity
	scale.y=YSize+cos(animTick*YFrequency)*YIntencity
	
	animTick+=1
