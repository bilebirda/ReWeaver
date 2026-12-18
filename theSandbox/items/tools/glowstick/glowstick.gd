extends Enemy

@onready var sprite = $Sprite

var ticksAlive :float=0.0

var landed :bool = false

func _process(delta):
	ticksAlive += delta
	var vel = getVelocity()
	
	if ticksAlive > 0.166:
		vel.y += 1000 * delta
	
	setVelocity(vel)
	
	#if !landed:
		#if vel.x > 0:
			##sprite.rotate(64.0 * delta)
			#sprite.rotation+=(vel.x+vel.y)*0.5
		#else:
			##sprite.rotate(-64.0 * delta)
			#sprite.rotation-=(vel.x+vel.y)*0.5
	
	var collider = move_and_collide(velocity*delta)
	if collider:
		velocity = velocity.bounce(collider.get_normal()) * 0.5
		landed = true
		
	if ticksAlive > 600:
		queue_free()
	
	setLight(0.7)
	
	#if vel.y < 0:

	sprite.rotation+=vel.x*0.1
