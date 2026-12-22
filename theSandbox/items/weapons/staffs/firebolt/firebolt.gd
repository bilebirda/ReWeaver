extends Enemy

var life :float= 0.0
var dead :bool= false

var deadTicks :float=0.0

var hitplayer :bool = false

var tick :int=0

var jumpsLeft :int=4

@onready var shadow = preload("res://items/weapons/staffs/firebolt/shadow.tscn")

@onready var death = preload("res://items/weapons/staffs/firebolt/death.tscn")

@onready var smoke = preload("res://items/weapons/staffs/firebolt/smoke.tscn")

func _ready():
	if hitplayer:
		$Hurtbox.enemyBox = true
		$Hurtbox.damage = 25

func _process(delta):
	
	if tick%2==0 and not dead:
		var ins = shadow.instantiate()
		ins.position = position
		ins.rotation = $Sprite2D.rotation
		get_parent().add_child(ins)
	
	if dead:
		deadTicks += delta
		if deadTicks > 1.0:
			queue_free()
		return
	
	var vel = getVelocity()
	vel.y += 1000 * delta
	setVelocity(vel)
	
	$Sprite2D.rotate(vel.x*0.5)
	
	var collider = move_and_collide(velocity*delta)
	if collider:
		jumpsLeft-=1
		velocity = velocity.bounce(collider.get_normal())
		SoundManager.playSound("items/magic/firebolt1",global_position,0.8,0.1)
	
	life += delta
	
	if jumpsLeft == 0.0:
		deactivate()
	if life > 5.0:
		deactivate()
	if $RayCast2D.is_colliding():
		deactivate()
	if getWater() > 0.5:
		var ins2 = smoke.instantiate()
		ins2.position = position
		get_parent().add_child(ins2)
		deactivate()
		SoundManager.playSound("items/magic/firebolt2",global_position,1.0,0.1)
	
	setLight(0.6)
	
	tick += 1

func _on_hurtbox_hitsomething():
	deactivate()

func deactivate():
	var ins3 = death.instantiate()
	ins3.position = position
	ins3.rotation = $Sprite2D.rotation
	get_parent().add_child(ins3)
	SoundManager.playSound("items/magic/firebolt3",global_position,1.0,0.1)
	dead = true
	$Hurtbox.queue_free()
	$Sprite2D.visible=false
	$Sprite2D2.visible=false
