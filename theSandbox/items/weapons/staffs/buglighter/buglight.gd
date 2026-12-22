extends Enemy

var tick :int= 0

var dead :bool= false

var pierced :int= 0

var canPierce :int= 1

var alt :bool= bool(randi()%2) 

var lifeTime :int= 50

@onready var deathScene = preload("res://items/weapons/staffs/buglighter/deathPart.tscn")

@onready var part = preload("res://items/weapons/staffs/buglighter/part.tscn")

func _process(delta: float):
	if dead:
		queue_free()
		return
	
	anim()
	
	var hah :float= tick*0.1
	var heh :float= (tick/5)*0.1
	if alt:
		position.x+=sin(hah)*heh
		position.y+=cos(hah)*heh
	else:
		position.x+=cos(hah)*heh
		position.y+=sin(hah)*heh
	
	var vel = getVelocity() * 1.03
	
	setVelocity(vel)
	
	var collider = move_and_collide(velocity*delta)
	
	if collider:
		deactivate()
	if tick > lifeTime:
		deactivate()
	tick+=1

func anim():
	if tick%15==0:
		var ins2 = part.instantiate()
		ins2.position = position
		get_parent().add_child(ins2)
	
	$spr/Sprite2D2.modulate.a=0.5+ sin(tick*0.1)*0.5
	
	$spr/Sprite2D3.scale.y=1.0+ sin(tick*0.1)*0.5
	$spr/Sprite2D3.scale.x=1.0+ cos(tick*0.1)*0.5
	
	$spr/Sprite2D4.scale.y=1.3+ cos(tick*0.05)*0.5
	$spr/Sprite2D4.scale.x=1.3+ sin(tick*0.05)*0.5
	$spr/Sprite2D4.rotate(0.1)

func _on_hurtbox_hitsomething():
	if pierced == canPierce:
		deactivate()
		return
	pierced += 1
	
	$spr/Sprite2D4.hide()
	$spr/Sprite2D.hide()
	$spr.modulate.r-=0.5
	$spr.modulate.b-=0.25
	
	$Hurtbox.damage=4
	lifeTime += 20
	SoundManager.playSound("items/magic/buglighter1",global_position,1.0,0.2)

func deactivate():
	SoundManager.playSound("items/magic/buglighter2",global_position,0.5,0.2)
	var ins = deathScene.instantiate()
	ins.position = position
	get_parent().add_child(ins)
	var ins2 = part.instantiate()
	ins2.position = position
	ins2.amount = 5
	get_parent().add_child(ins2)
	
	dead = true
	$Hurtbox.queue_free()
	$spr.self_modulate.a-=0.1
