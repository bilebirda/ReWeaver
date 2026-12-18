extends Enemy

@onready var sprite = $Knife
@onready var particle = preload("res://items/weapons/throwingknives/knifeDestroyParticle.tscn")

var ticksAlive :float=0

func part():
	var ins = particle.instantiate()
	ins.position = position
	ins.rotation = GlobalRef.camera.rotation
	get_parent().add_child(ins)
	$Knife.hide()
	SoundManager.playSound("items/arrowLand",global_position,1.0,0.1)
	queue_free()

func _process(delta):
	ticksAlive += delta
	var vel = getVelocity()
	
	if ticksAlive > 0.166:
		vel.y += 1000 * delta
	
	setVelocity(vel)
	
	if vel.x > 0:
		sprite.rotate(64.0 * delta)
	else:
		sprite.rotate(-64.0 * delta)
	
	var collider = move_and_collide(velocity*delta)
	if collider:
		if randf()<0.75:
			part()
			return
		set_process(false)
		$Hurtbox/CollisionShape2D.disabled=true
		SoundManager.playSound("items/arrowLand",global_position,1.0,0.1)
		sprite.rotation = collider.get_normal().angle() - (PI/2) + randf_range(-0.3, 0.3)
		sprite.z_index = -2
		
	if ticksAlive > 300.0:
		part()

func _on_hurtbox_hitsomething():
	part()


func _on_player_body_entered(body):
	if !is_processing():
		PlayerData.addItem(3169,1)
		var itemData = ItemData.getItem(3169)
		Indicators.itemPopup(itemData.itemName,1,global_position)
		SoundManager.playSound("inventory/pickupItem",global_position,1.0,0.12,"INVENTORY")
		queue_free()
