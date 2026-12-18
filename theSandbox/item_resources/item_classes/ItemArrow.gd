extends Item
class_name ItemArrow

@export var flame: bool = false

@export var arrowTexture: Texture2D
@export var arrowGlowTexture: Texture2D

@export var damage :int= 3
@export var velocityMultiplier :float= 1

@export var statusInflictors :Array[StatusInflictor] = []
